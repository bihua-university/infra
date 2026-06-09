{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  wheel,
  a2a-sdk,
  aiohttp,
  anthropic,
  atlassian-python-api,
  azure-devops,
  azure-identity,
  boto3,
  certifi,
  dynaconf,
  fastapi,
  giteapy,
  gitpython,
  google-cloud-aiplatform,
  google-cloud-storage,
  gunicorn,
  html2text,
  jinja2,
  langfuse,
  litellm,
  loguru,
  msrest,
  openai,
  pydantic,
  pygithub,
  pyjwt,
  pytest,
  pytest-asyncio,
  pytest-cov,
  python-gitlab,
  pyyaml,
  retry,
  starlette-context,
  tenacity,
  tiktoken,
  ujson,
  uvicorn,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "pr-agent";
  version = "0.36.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "The-PR-Agent";
    repo = "pr-agent";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YZZ1T4Re9FNFX7Jz68794AX/e9d9KseJUfW3QMancXc=";
  };

  build-system = [
    setuptools
    wheel
  ];

  pythonRelaxDeps = true;
  dependencies = [
    a2a-sdk
    aiohttp
    anthropic
    atlassian-python-api
    azure-devops
    azure-identity
    boto3
    certifi
    dynaconf
    fastapi
    giteapy
    gitpython
    google-cloud-aiplatform
    google-cloud-storage
    gunicorn
    html2text
    jinja2
    langfuse
    litellm
    loguru
    msrest
    openai
    pydantic
    pygithub
    pyjwt
    pytest
    pytest-asyncio
    pytest-cov
    python-gitlab
    pyyaml
    retry
    starlette-context
    tenacity
    tiktoken
    ujson
    uvicorn
  ];

  pythonImportsCheck = [
    "pr_agent"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "PR Agent: The Original Open-Source PR Reviewer.  This project It is not the Qodo free tier";
    homepage = "https://github.com/The-PR-Agent/pr-agent";
    changelog = "https://github.com/The-PR-Agent/pr-agent/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jinser ];
  };
})
