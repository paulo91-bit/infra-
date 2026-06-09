resource "aws_ssm_parameter" "openai_key" {
  name        = "/${var.app_name}/openai-api-key"
  type        = "SecureString"
  value       = var.openai_api_key
  description = "OpenAI API key for Kinetix Engine"

  tags = { Name = "${var.app_name}-openai-key" }
}