# GitOps prerequisites

This state owns the GitOps CodeBuild service role, the GitHub deployment role,
EKS access entry and policy association, and the runner security group and
rules. The separate `terraform_gitops_runner` state owns the CodeBuild project,
webhook and log group. Argo CD installation remains in `kubernetes_prod_gitops`.

Deploy the EKS infrastructure first. Apply the infrastructure runner webhook
change before dispatching **GitOps Prerequisites Deployment**. That workflow
assumes `AWS_TERRAFORM_ROLE_ARN` and uses the state key
`gitops/prerequisites/terraform.tfstate` in `file-api-bootstrap-tf-state`.
The role needs permission to read and write that state and manage the IAM, EKS
and VPC resources in this configuration.

After applying prerequisites, set these GitHub repository variables from
`terraform output` in this directory, then run **GitOps Runner Setup**:

| GitHub variable | Terraform output | Format |
| --- | --- | --- |
| `GITOPS_VPC_ID` | `vpc_id` | String |
| `GITOPS_PRIVATE_SUBNET_IDS` | `private_subnet_ids` | JSON array, for example `["subnet-1","subnet-2"]` |
| `GITOPS_RUNNER_SECURITY_GROUP_ID` | `gitops_runner_security_group_id` | String |

## Existing installations

Do not apply either configuration until existing prerequisites are migrated.
Stop both workflows and back up both remote states first. Inspect the old
`runners/gitops/terraform.tfstate` state to determine which of these addresses
exist and record their AWS identifiers:

- `module.devops_access.aws_iam_role.gitops_codebuild`
- `module.devops_access.aws_iam_role_policy.gitops_codebuild`
- `module.devops_access.aws_iam_role.github_eks_platform_deployer`
- `module.devops_access.aws_iam_role_policy.github_eks_platform_deployer`
- `module.devops_access.aws_eks_access_entry.github_eks_platform_deployer`
- `module.devops_access.aws_eks_access_policy_association.github_eks_platform_deployer`
- `module.devops_access.aws_security_group.gitops_runner`
- `module.devops_access.aws_vpc_security_group_egress_rule.gitops_runner`
- `module.devops_access.aws_vpc_security_group_ingress_rule.eks_from_gitops`

Import each existing resource into the same address in this project's state,
using the AWS provider's documented import identifier for that resource type.
The `removed` blocks in the old configuration subsequently remove those objects
from its state without deleting them. While both states refer to the same
objects, keep both workflows stopped and do not apply the prerequisites state.
After the imports, plan and apply the runner configuration to complete the
handover; verify that its plan only forgets those objects and does not delete
or replace the runner. Then plan the prerequisites project and verify its
resources are imported without unintended replacement before applying it.
Resources absent from the old state need no import and will be created by the
prerequisites project. Re-enable workflows only after both plans are reviewed.
