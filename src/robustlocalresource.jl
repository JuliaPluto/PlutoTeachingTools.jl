
"""
    RobustLocalResource(url, path, html_attributes...; [cache])

Use the local file at `path` when it exists and is not empty, falling back to `url`, so that
a notebook keeps working whether or not its files were distributed with it.

- `html_attributes`: pairs passed on to the HTML element, such as `:width => 400`.
- `cache`: if `true` (the default), download a missing file to `path` and use that copy. If
  `false`, write nothing and use `url` directly.
"""
function RobustLocalResource(
    url::AbstractString, path::AbstractString, html_attributes::Pair...; cache::Bool=true
)
    if !(contains(url, r"^http") || contains(url, r"^ftp")) &&
        (contains(path, r"^http") || contains(path, r"^ftp"))
        @warn "It looks like call to RobustLocalResource has incorrect order of url and path."
        url, path = path, url
    end

    if isfile(path) && filesize(path) > 0
        return LocalResource(path, html_attributes...)
    elseif cache
        mkpath(dirname(path))
        download(url, path)
        LocalResource(path, html_attributes...)
    else
        Resource(url, html_attributes...)
    end
end
