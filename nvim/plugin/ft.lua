vim.filetype.add({
    filename = {
        ['.prettierrc'] = 'json',
        ['.env'] = 'sh',
        ['.envrc'] = 'sh',
        ['.env.production'] = 'sh',
    },
    extension = {
        mdx = 'markdown.mdx',
    },
})
