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
##  domain.tf
##
##  Cognito user pool domain.
## ----------------------------------------------------------------------------

resource "aws_cognito_user_pool_domain" "domain" {
  count = !local.enabled || var.domain_name == null || module.context.domain_name == "" ? 0 : 1

  domain          = var.domain_name
  certificate_arn = var.acm_certificate_arn
  user_pool_id    = try(aws_cognito_user_pool.pool[0].id, "")
}