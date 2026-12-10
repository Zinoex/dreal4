"""Exposes the FlexLexer.h that ships with Homebrew's flex on macOS.

A generated C++ scanner must be compiled against the FlexLexer.h of the flex
that generated it (flex >= 2.7 even checks the version). On Linux the system
flex is 2.6.4, which matches the copy in third_party/com_github_westes_flex.
On macOS we run Homebrew's flex (see the `lexyacc_remote` toolchain), so its
own header is used instead.
"""

def _impl(repository_ctx):
    hdrs = []
    if repository_ctx.os.name == "mac os x":
        if repository_ctx.path("/opt/homebrew/opt").exists:
            homebrew_opt = "/opt/homebrew/opt"
        else:
            homebrew_opt = "/usr/local/opt"
        header = repository_ctx.path(homebrew_opt + "/flex/include/FlexLexer.h")
        if not header.exists:
            fail("Unable to find %s; run `brew install flex`." % header)
        repository_ctx.symlink(header, "FlexLexer.h")
        hdrs = ["FlexLexer.h"]
    repository_ctx.file("BUILD.bazel", content = """\
cc_library(
    name = "flex_lexer_h",
    hdrs = {hdrs},
    includes = ["."],
    visibility = ["//visibility:public"],
)
""".format(hdrs = repr(hdrs)))

flex_lexer_h_repository = repository_rule(
    implementation = _impl,
    local = True,
)
