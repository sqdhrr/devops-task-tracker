terraform {
  required_providers {
    render = {
      source  = "render-oss/render"
      version = "1.9.1"
    }
  }
}

provider "render" {}

resource "render_web_service" "task_tracker" {
  name   = "devops-app"
  plan   = "free"
  region = "frankfurt"

  health_check_path = "/health"

  runtime_source = {
    docker = {
      repo_url            = "https://github.com/sqdhrr/devops-task-tracker"
      branch              = "main"
      auto_deploy         = true
      auto_deploy_trigger = "commit"
      dockerfile_path     = "./Dockerfile"
    }
  }

  lifecycle {
    ignore_changes = [
      env_vars,
      environment_id,
      maintenance_mode
    ]
  }
}