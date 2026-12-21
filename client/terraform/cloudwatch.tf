# This is where your application logs will be stored
resource "aws_cloudwatch_log_group" "website" {
  name              = "/ecs/${var.project}-website"
  retention_in_days = 14
}

# When the CPU usage goes above 70%, we want the cloudwatch to notify us 
# CloudWatch alarm for CPU usage
resource "aws_cloudwatch_metric_alarm" "ecs_cpu_high" {
  alarm_name          = "${var.project}-website-high-cpu"
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods = 2 # If the CPU is above 70% for both consecutive periods, the alarm enters the alarm state
  metric_name        = "CPUUtilization"
  namespace          = "AWS/ECS"

  period    = 300 # Every 5 minutes cloudwatch will check your CPU utilization
  statistic = "Average"
  threshold = 10

  dimensions = {
    ClusterName = module.ecs_cluster.cluster_name
    ServiceName = module.ecs_service.ecs_service_name
  }

  alarm_description  = "ECS website CPU utilization is above 70%"
  treat_missing_data = "notBreaching"
}

# Create a CloudWatch Metric Filter that will search your application logs for the word ERROR
resource "aws_cloudwatch_log_metric_filter" "website_errors" {
  name           = "website-error-filter"
  log_group_name = aws_cloudwatch_log_group.website.name
  pattern        = "ERROR"

  metric_transformation {
    name      = "ApplicationErrors"
    namespace = "Website/Monitoring"
    value     = "1"
  }
}

# This is an alarm for our errors
resource "aws_cloudwatch_metric_alarm" "website_errors" {
  alarm_name          = "${var.project}-website-application-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  evaluation_periods = 1
  metric_name        = "ApplicationErrors"
  namespace          = "Website/Monitoring"

  period    = 60
  statistic = "Sum"
  threshold = 1

  alarm_description = "An application error was detected on the website."

  treat_missing_data = "notBreaching"
}
