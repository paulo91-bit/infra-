output "alb_url" {
  description = "Your app's public URL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "ecr_repository_url" {
  description = "Push Docker images here"
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "codedeploy_app_name" {
  value = aws_codedeploy_app.app.name
}