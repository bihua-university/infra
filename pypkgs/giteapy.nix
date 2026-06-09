{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  certifi,
  python-dateutil,
  six,
  urllib3,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "giteapy";
  version = "1.0.8";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dblueai";
    repo = "giteapy";
    tag = finalAttrs.version;
    hash = "sha256-GF/On/hY4boWnYz7zyDR8SJK6r44L6igq2iHnlwh2xA=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    certifi
    python-dateutil
    setuptools
    six
    urllib3
  ];

  pythonImportsCheck = [
    "giteapy"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Python SDK for Gitea - A painless, self-hosted Git service";
    homepage = "https://github.com/dblueai/giteapy";
    license = lib.licenses.mit; # XXX: unfree
    maintainers = with lib.maintainers; [ jinser ];
  };
})

