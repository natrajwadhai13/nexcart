output "eks_cluster_role_arn" {
  value = aws_iam_role.cluster.arn
}

output "eks_node_role_arn" {
  value = aws_iam_role.node.arn
}

output "eks_security_group_id" {
  value = aws_security_group.eks.id
}
