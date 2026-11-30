terraform {
  backend "s3" {
    key          = "kubernetes/state.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

