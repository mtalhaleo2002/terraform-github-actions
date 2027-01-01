# Terraform with GitHub Actions

Terraform creates one EC2 instance on AWS. Every push to `main` deploys it through GitHub Actions.

```
git push -> GitHub Actions -> init -> fmt -> validate -> plan -> apply -> EC2
                                |
                                +-- state stored in S3
```

## Files

| File | Purpose |
|---|---|
| `versions.tf` | Terraform and AWS provider versions, S3 backend |
| `main.tf` | EC2 instance (Amazon Linux 2023, `t3.micro`) |
| `outputs.tf` | Instance ID and public IP |
| `.github/workflows/terraform.yml` | Deploy and destroy pipeline |
| `iam/policy.json` | Permissions for the project's own IAM user |

## Setup (once)

Run from this folder with an AWS admin profile.

1. Create the state bucket:

   ```bash
   aws s3 mb s3://tf-gha-state-054896498517 --region ap-south-1
   aws s3api put-bucket-versioning --bucket tf-gha-state-054896498517 \
     --versioning-configuration Status=Enabled
   ```

2. Create the IAM user and attach the policy:

   ```bash
   aws iam create-user --user-name terraform-github-actions
   aws iam put-user-policy --user-name terraform-github-actions \
     --policy-name terraform-github-actions-policy \
     --policy-document file://iam/policy.json
   aws iam create-access-key --user-name terraform-github-actions
   ```

3. Save the new keys in a local profile: `aws configure --profile tf-gha` (region `ap-south-1`).

4. In the GitHub repository, open **Settings > Secrets and variables > Actions** and add:
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`

Never commit the keys.

## Test locally

```bash
export AWS_PROFILE=tf-gha
terraform init
terraform validate
terraform plan
```

Requires Terraform 1.10 or newer.

## Deploy

Push to `main`. The run appears in the **Actions** tab.

## Destroy

**Actions > Terraform > Run workflow > destroy**. Do this when finished, because a running instance can cost money.
