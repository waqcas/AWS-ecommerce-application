resource "aws_sns_topic" "standard_topic" {
  name = "ecommerce-order-events"
  display_name = "ecommerce-order-events"
}

resource "aws_sqs_queue" "ecommerce_order_shipping" {
  name = "ecommerce-order-shipping"
  
  delay_seconds              = 0
  max_message_size           = 262144 # 256 KB
  message_retention_seconds  = 345600 # 4 Days
  receive_wait_time_seconds  = 0
  visibility_timeout_seconds = 30
 
}



resource "aws_sns_topic_subscription" "sqs_subscription" {
  topic_arn = aws_sns_topic.standard_topic.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.ecommerce_order_shipping.arn
}

resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.standard_topic.arn
  protocol  = "email"
  endpoint  = "waqcas@gmail.com"
}

resource "aws_sqs_queue_policy" "sqs_policy" {
  queue_url = aws_sqs_queue.ecommerce_order_shipping.id
              
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "_owner_statement"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "SQS:*"
        Resource = aws_sqs_queue.ecommerce_order_shipping.arn
      },      
      {
        Sid    = "AllowSNSPublishToSQS"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.ecommerce_order_shipping.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_sns_topic.standard_topic.arn
          }
        }
      }
    ]})
}