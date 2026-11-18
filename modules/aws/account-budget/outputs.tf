output "budget_id" {
  description = "ID of the AWS Cost Budget"
  value       = aws_budgets_budget.monthly_cost.id
}
