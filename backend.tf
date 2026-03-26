terraform {
  cloud {
    organization = "hashi-demos-apj"

    workspaces {
      name    = "sandbox_consumer_serverlessdemo-rsa"
      project = "sandbox"
    }
  }
}
