rex.bind("ctrl+t>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+t>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+t>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+t>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+t>ctrl+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+t>ctrl+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+t>ctrl+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+t>ctrl+l", "pane.resize", { direction = "right" })

rex.bind("ctrl+t>shift+h", "pane.split", { direction = "left" })
rex.bind("ctrl+t>shift+j", "pane.split", { direction = "down" })
rex.bind("ctrl+t>shift+k", "pane.split", { direction = "up" })
rex.bind("ctrl+t>shift+l", "pane.split", { direction = "right" })

rex.bind("ctrl+t>alt+shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+t>alt+shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+t>alt+shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+t>alt+shift+l", "pane.move", { direction = "right" })

rex.bind("ctrl+t>f", "pane.float")

rex.bind("ctrl+t>;", "pane.copy_mode.enter")

rex.bind("ctrl+t>n", "client.tab.next")
rex.bind("ctrl+t>p", "client.tab.previous")
rex.bind("ctrl+t>c", "client.tab.new")
rex.bind("ctrl+t>shift+7", "client.tab.close")

-- Keep Ctrl+T available to terminal programs.
rex.bind("ctrl+t>ctrl+t", "pane.send_key", { key = "ctrl+t" })

-- Open Diff: review the source pane's jj repository against trunk() in hunk.
-- The diff covers trunk()..@, so it shows the branch's own commits plus the
-- working copy, as a pull request would.

-- Returns the source pane's working directory as a plain path, or nil and a
-- reason. It prefers the directory the shell reports as an OSC 7 file:// URL,
-- then falls back to the working directory of the pane's foreground process,
-- then of the nearest ancestor that has one.
local function pane_directory(ctx)
    if not ctx.block_id then
        return nil, "no source pane"
    end
    local target = { session_id = ctx.session_id, block_id = ctx.block_id }

    local status = rex.block.call("com.superlogical.terminal", "pwd", target)
    local url = status and status.pwd or ""
    local path = url:match("^file://[^/]*(/.*)$") or url
    path = path:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16))
    end)
    if path ~= "" then
        return path
    end

    local process, err = rex.block.call("com.superlogical.terminal", "process", target)
    if not process then
        return nil, err
    end
    if process.foreground and process.foreground.cwd then
        return process.foreground.cwd
    end
    for _, ancestor in ipairs(process.ancestors or {}) do
        if ancestor.cwd then
            return ancestor.cwd
        end
    end
    return nil, "could not find the pane's working directory"
end

-- Actions run in the Rex server, whose PATH lacks the nix profile.
local jj_bin = "/etc/profiles/per-user/lex/bin/jj"

-- Returns the tab title for a diff of dir, such as "my-feature->master". The
-- head is the newest bookmark in trunk()..@, or @'s short change id when the
-- branch has none. A directory outside a jj repository shows just "diff".
local function diff_title(dir)
    -- Runs a read-only jj log in dir and returns its output, or "" on failure.
    local function jj(revset, template)
        local result = rex.exec({
            jj_bin,
            "-R",
            dir,
            "log",
            "--ignore-working-copy",
            "--no-graph",
            "-r",
            revset,
            "-T",
            template,
        })
        if not (result and result.ok) then
            return ""
        end
        return (result.stdout:match("[^\n]*"))
    end
    local bookmarks = 'local_bookmarks.map(|b| b.name()).join(",")'
    local head = jj("latest(heads((trunk()..@) & bookmarks()))", bookmarks)
    if head == "" then
        head = jj("@", "change_id.shortest()")
    end
    if head == "" then
        return "diff"
    end
    local base = jj("trunk()", bookmarks)
    return head .. "->" .. (base ~= "" and base or "trunk")
end

-- The hunk command for dir. hunk detects the jj repository and runs
-- `jj diff -r 'trunk()..@'`, which snapshots the working copy first.
local function hunk_block(dir)
    return {
        block = {
            flavor = "com.superlogical.terminal.shell",
            options = {
                cwd = dir,
                command = { "hunk", "diff", "trunk()..@" },
            },
        },
    }
end

rex.action({
    name = "open_diff_pane",
    title = "Open Diff in Pane",
    run = function(ctx)
        local dir, err = pane_directory(ctx)
        if not dir then
            error("Open Diff: " .. tostring(err))
        end
        return rex.call("session.new_split", {
            session_id = ctx.session_id,
            anchor_block_id = ctx.block_id,
            direction = "horizontal",
            side = "after",
            focus = true,
            layout = hunk_block(dir),
        })
    end,
})

rex.action({
    name = "open_diff_tab",
    title = "Open Diff in Tab",
    run = function(ctx)
        local dir, err = pane_directory(ctx)
        if not dir then
            error("Open Diff: " .. tostring(err))
        end
        return rex.call("session.new_window", {
            session_id = ctx.session_id,
            window_label = diff_title(dir),
            focus = true,
            layout = hunk_block(dir),
        })
    end,
})

-- Editor Layout: Neovim in the source pane, with Claude in a split to its
-- right.
rex.action({
    name = "editor_layout",
    title = "Editor Layout",
    run = function(ctx)
        local dir, err = pane_directory(ctx)
        if not dir then
            error("Editor Layout: " .. tostring(err))
        end
        rex.call("session.new_split", {
            session_id = ctx.session_id,
            anchor_block_id = ctx.block_id,
            direction = "horizontal",
            side = "after",
            ratio = 0.7,
            focus = false,
            layout = {
                block = {
                    flavor = "com.superlogical.terminal.shell",
                    options = { cwd = dir, initial_input = "claude\n" },
                },
            },
        })
        -- The shell reads this after the invoking Rex CLI returns.
        return rex.call("block.method", {
            session_id = ctx.session_id,
            block_id = ctx.block_id,
            method = "write",
            args = { data = "nvim\n" },
        })
    end,
})

rex.bind("ctrl+t>e", "editor_layout")

-- Run Tests: runs a test command in a split beside the source pane. Without a
-- cmd it asks for one in the command palette: pick a suggestion or type any
-- command. The last command for the pane's directory is listed first.

-- The last test command run in each directory, until the config reloads.
local last_test = {}

-- Suggested test commands, each shown when its marker file is in the project.
local test_commands = {
    { cmd = "just test", files = { "justfile", "Justfile" } },
    { cmd = "cargo test", files = { "Cargo.toml" } },
    { cmd = "mix test", files = { "mix.exs" } },
    { cmd = "pnpm run test", files = { "package.json" } },
    { cmd = "go test ./...", files = { "go.mod" } },
}

-- Returns the palette items for dir: the last command run there, then the
-- suggestions whose marker file dir has, or every suggestion when none match.
local function test_items(dir)
    local function has(name)
        local f = io.open(dir .. "/" .. name)
        if f then
            f:close()
        end
        return f ~= nil
    end
    local items, seen = {}, {}
    local function add(cmd, detail)
        if not seen[cmd] then
            seen[cmd] = true
            table.insert(items, { id = cmd, icon = "terminal", detail = detail })
        end
    end
    if last_test[dir] then
        add(last_test[dir], "last run")
    end
    local matched = false
    for _, entry in ipairs(test_commands) do
        for _, file in ipairs(entry.files) do
            if has(file) then
                add(entry.cmd, file)
                matched = true
                break
            end
        end
    end
    if not matched then
        for _, entry in ipairs(test_commands) do
            add(entry.cmd)
        end
    end
    return items
end

rex.action({
    name = "run_tests",
    title = "Run Tests…",
    args = { cmd = "string?" },
    run = function(ctx, args)
        local dir, err = pane_directory(ctx)
        if not dir then
            error("Run Tests: " .. tostring(err))
        end
        local cmd = args.cmd
        if not cmd then
            local choice, why = rex.ui.pick({
                title = "Run Tests",
                placeholder = "Pick or type a command",
                confirm = "Run tests",
                items = test_items(dir),
                allow_other = true,
            })
            if choice == nil then
                if why == "cancelled" then
                    return
                end
                error("Run Tests: no test command for " .. dir .. " (" .. why .. ")")
            end
            cmd = type(choice) == "table" and choice.text or choice
            cmd = cmd:match("^%s*(.-)%s*$")
            if cmd == "" then
                return
            end
        end
        last_test[dir] = cmd

        return rex.call("session.new_split", {
            session_id = ctx.session_id,
            anchor_block_id = ctx.block_id,
            direction = "horizontal",
            side = "after",
            focus = false,
            layout = {
                block = {
                    flavor = "com.superlogical.terminal.shell",
                    options = {
                        cwd = dir,
                        -- fish rather than sh: the Rex server's PATH lacks the nix profile.
                        command = { "/run/current-system/sw/bin/fish", "-c", cmd },
                        exit = { on_completion = false }, -- keep the output
                    },
                },
            },
        })
    end,
})

rex.bind("ctrl+t>t", "run_tests")
