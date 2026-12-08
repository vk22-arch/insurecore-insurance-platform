# Git change governance

Recommended GitHub repository settings:
1. Protect `main`: require pull request, one or two reviewers, status checks, conversation resolution, no force push/deletion.
2. Require CODEOWNERS review for `.github/CODEOWNERS` and rating/eligibility files.
3. Require issue links in PRs and conventional commit messages.
4. Require migration review and backward-compatible expand/contract migrations.
5. Tag reviewed releases `vMAJOR.MINOR.PATCH`; attach release notes and test evidence.
6. Store deployment secrets in GitHub Actions secrets/environments; require environment approval for production.
7. Never commit `.env`, credentials, customer records or real policy documents.
