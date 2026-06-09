# ============================================================
# AUTO SCALING TARGET
# ============================================================

resource "aws_appautoscaling_target" "ecs" {
  max_capacity       = 3
  min_capacity       = 0        # allows scale to zero
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  depends_on = [aws_ecs_service.app]
}

# ============================================================
# SCALE UP — when requests are coming in
# ============================================================

resource "aws_appautoscaling_policy" "scale_up" {
  name               = "${var.app_name}-scale-up"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ExactCapacity"
    cooldown                = 60
    metric_aggregation_type = "Maximum"

    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = 1
    }
  }
}

# ============================================================
# SCALE DOWN — when no requests for 10 minutes
# ============================================================

resource "aws_appautoscaling_policy" "scale_down" {
  name               = "${var.app_name}-scale-down"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ExactCapacity"
    cooldown                = 120
    metric_aggregation_type = "Maximum"

    step_adjustment {
      metric_interval_upper_bound = 0
      scaling_adjustment          = 0   # scale to zero
    }
  }
}

# ============================================================
# CLOUDWATCH ALARMS
# ============================================================

# Alarm fires when there ARE requests → wake up
resource "aws_cloudwatch_metric_alarm" "scale_up" {
  alarm_name          = "${var.app_name}-has-traffic"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "RequestCountPerTarget"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Scale up when requests arrive"
  alarm_actions       = [aws_appautoscaling_policy.scale_up.arn]

  dimensions = {
    TargetGroup  = aws_lb_target_group.blue.arn_suffix
    LoadBalancer = aws_lb.main.arn_suffix
  }
}

# Alarm fires when NO requests for 10 minutes → sleep
resource "aws_cloudwatch_metric_alarm" "scale_down" {
  alarm_name          = "${var.app_name}-no-traffic"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 10     # 10 x 60s = 10 minutes of silence
  metric_name         = "RequestCountPerTarget"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Scale to zero after 10 mins of no traffic"
  alarm_actions       = [aws_appautoscaling_policy.scale_down.arn]

  dimensions = {
    TargetGroup  = aws_lb_target_group.blue.arn_suffix
    LoadBalancer = aws_lb.main.arn_suffix
  }
}