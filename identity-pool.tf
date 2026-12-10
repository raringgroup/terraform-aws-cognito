## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
## ----------------------------------------------------------------------------
##
##  identity-pool.tf
##
##  Cognito identity pool and role attachments.
## ----------------------------------------------------------------------------

resource "aws_cognito_identity_pool" "main" {
  count                            = local.identity_pool_enabled ? 1 : 0
  identity_pool_name               = var.identity_pool_name
  allow_unauthenticated_identities = var.allow_unauthenticated_identities
  allow_classic_flow               = var.allow_classic_flow
  developer_provider_name          = var.developer_provider_name
  supported_login_providers        = var.supported_login_providers
  saml_provider_arns               = var.saml_provider_arns
  openid_connect_provider_arns     = var.openid_connect_provider_arns
  tags                             = var.identity_pool_tags

  dynamic "cognito_identity_providers" {
    for_each = var.enable_cognito_identity_providers == true ? [1] : []
    content {
      client_id               = var.cognito_identity_providers_client_id
      provider_name           = var.cognito_identity_providers_provider_name
      server_side_token_check = var.cognito_identity_providers_server_side_token_check
    }
  }
}

resource "aws_cognito_identity_pool_roles_attachment" "main" {
  count            = local.identity_pool_enabled && var.enable_identity_pool_roles_attachment == true ? 1 : 0
  identity_pool_id = aws_cognito_identity_pool.main[0].id
  roles            = var.cognito_identity_pool_roles

  dynamic "role_mapping" {
    for_each = var.role_mapping_enabled ? [1] : []

    content {
      identity_provider         = var.role_mapping_identity_provider
      ambiguous_role_resolution = var.role_mapping_ambiguous_role_resolution
      type                      = var.role_mapping_type

      dynamic "mapping_rule" {
        for_each = var.role_mapping_enabled ? [1] : []

        content {
          claim      = var.role_mapping_mapping_rule_claim
          match_type = var.role_mapping_mapping_rule_match_type
          role_arn   = var.cognito_identity_pool_iam_role_arn
          value      = var.role_mapping_mapping_rule_match_value
        }
      }
    }
  }
}

