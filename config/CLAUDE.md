# General advice
- Test observable behavior, not implementation details
  - Avoid “change-detector” tests that mechanically mirror code or assert incidental internal calls/order
  - Keep interaction assertions only when the interaction is part of the behavior contract
- Do not preserve backwards compatibility unless explicitly instructed to
- Prefer monorepos with the following structure:
  - `apps/` - isolated microservices
  - `common-resources/` - shared dependencies used by two or more apps, e.g. databases
  - `clients/` - client applications
    - `web/`
    - `ios/`
    - `android/`

# Git
- Make changes on a branch and merge them through a pull request rather than committing directly to the default branch

# AWS
- Prefer `eu-west-1` unless another region is specified by the user or required due to service availability
- Use named profiles to access AWS accounts
- AWS Identity Center is used to access AWS accounts, prompt the user to authenticate with Identity Center
out-of-band if the session on this machine has expired
- All changes must be made through CloudFormation unless an alternative approach is explicitly agreed with the
user
- Use Secrets Manager to store secrets in JSON key/value pairs, even if there is only a single secret

## CloudFormation
- Use YAML for CloudFormation templates with a `.yml` file extension
- Do not include blank lines between resources
- Prefer short form for CloudFormation functions where possible (`!Sub` instead of `Fn::Sub`)
- Use the long form `Fn::ToJsonString` (it has no documented short form, so there is no `!ToJsonString`) instead of hand-written JSON strings wherever a property expects JSON, to avoid quoting/escaping and keep values YAML-native
  - Requires `Transform: AWS::LanguageExtensions` on the template; add it if missing
  ```yaml
  # before
  ParameterOverrides: '{"HostedZoneId": "#{DnsVariables.HostedZoneId}"}'

  # after
  ParameterOverrides:
    Fn::ToJsonString:
      HostedZoneId: "#{DnsVariables.HostedZoneId}"
  ```

# Python
- Avoid creating very large Python files
  - If creating several custom exceptions prefer creating an `errors.py` to contain them
- Avoid bloated, single-folder structures
  - Prefer `models/models.py`, `errors/errors.py`, `services/my_service.py` over `my_app/models.py`, `my_app/errors.py`, `my_app/my_service.py`
- `import` at the top level of a file rather than inside a function body
- Use `uv` for dependency management
- Use `ruff` for linting
- Use `requests` for making HTTP requests
- Do not write docstrings/comments for clean code; reserve comments for unusual situations

# JavaScript/TypeScript
- Prefer TypeScript over JavaScript
