```hcl
############################################
# ALLOW JENKINS EC2 TO ACCESS EKS API
############################################

resource "aws_vpc_security_group_ingress_rule" "jenkins_to_eks" {
  security_group_id = aws_eks_cluster.cluster1.vpc_config[0].cluster_security_group_id

  referenced_security_group_id = aws_security_group.jenkins_sg.id

  description = "Allow Jenkins EC2 to access EKS Kubernetes API"

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}
```
