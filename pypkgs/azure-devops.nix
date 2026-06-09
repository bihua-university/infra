{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  nix-update-script,
  msrest,
}:

buildPythonPackage (finalAttrs: {
  pname = "azure-devops";
  version = "7.1.0b4";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "azure-devops-python-api";
    tag = finalAttrs.version;
    hash = "sha256-DWyNi5fhvBuBrO3X79aOhLUJFDJXTXPXJ37Of8eZ1wI=";
  };
  sourceRoot = "source/azure-devops";

  build-system = [
    setuptools
  ];

  dependencies = [
    msrest
  ];

  pythonImportsCheck = [
    "azure"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Azure DevOps Python API";
    homepage = "https://github.com/microsoft/azure-devops-python-api";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jinser ];
  };
})
