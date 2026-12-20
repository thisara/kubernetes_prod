removed {
  from = aws_iam_role.gitops_codebuild
  lifecycle { destroy = false }
}
removed {
  from = aws_iam_role_policy.gitops_codebuild
  lifecycle { destroy = false }
}
removed {
  from = aws_iam_role.github_eks_platform_deployer
  lifecycle { destroy = false }
}
removed {
  from = aws_iam_role_policy.github_eks_platform_deployer
  lifecycle { destroy = false }
}
removed {
  from = aws_eks_access_entry.github_eks_platform_deployer
  lifecycle { destroy = false }
}
removed {
  from = aws_eks_access_policy_association.github_eks_platform_deployer
  lifecycle { destroy = false }
}
removed {
  from = aws_security_group.gitops_runner
  lifecycle { destroy = false }
}
removed {
  from = aws_vpc_security_group_egress_rule.gitops_runner
  lifecycle { destroy = false }
}
removed {
  from = aws_vpc_security_group_ingress_rule.eks_from_gitops
  lifecycle { destroy = false }
}
