# Stands in for a real database, so you need no cloud account.
resource "terraform_data" "db" {
  input = "all customer orders"
}
