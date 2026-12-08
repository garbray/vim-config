-- Upstream mason-registry pins omnisharp-roslyn v2.0.0 but still points at the
-- *-net6.0.zip assets, which that release no longer ships (404). v2.0.0's
-- unsuffixed assets target net10.0 (rollForward LatestMajor). Drop this file
-- once mason-org/mason-registry fixes packages/omnisharp/package.yaml.
return {
	name = "omnisharp",
	description = "OmniSharp language server based on Roslyn workspaces. Requires dotnet (.NET 10).",
	homepage = "https://github.com/OmniSharp/omnisharp-roslyn",
	licenses = { "MIT" },
	languages = { "C#" },
	categories = { "LSP" },
	source = {
		id = "pkg:github/OmniSharp/omnisharp-roslyn@v2.0.0",
		asset = {
			{ target = "darwin_x64", file = "omnisharp-osx-x64.zip:libexec/" },
			{ target = "darwin_arm64", file = "omnisharp-osx-arm64.zip:libexec/" },
			{ target = "linux_x64", file = "omnisharp-linux-x64.zip:libexec/" },
			{ target = "linux_arm64", file = "omnisharp-linux-arm64.zip:libexec/" },
			{ target = "win_x64", file = "omnisharp-win-x64.zip:libexec/" },
			{ target = "win_arm64", file = "omnisharp-win-arm64.zip:libexec/" },
		},
	},
	bin = {
		OmniSharp = "dotnet:libexec/OmniSharp.dll",
	},
	neovim = {
		lspconfig = "omnisharp",
	},
}
