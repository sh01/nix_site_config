{
    # nixpkgs = x: (import ((fetchGit {url="/var/cache/root/git/nixpkgs"; ref = "l24.11";}) + "/${x}"));
    nixpkgs = x: (import ("/var/cache/root/git/nixpkgs/" + x));
}
