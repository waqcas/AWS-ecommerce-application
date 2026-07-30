resource "local_file" "example" {
  filename = "${path.module}/application-code/frontend/react-app/src/aws-config.js"
  content  = <<EOF
//  ********** config file starts here ***************************************
// aws-config.js
const awsConfig = {
  Auth: {
    Cognito: {  
      userPoolId: '${aws_cognito_user_pool.this.id}', 
      userPoolClientId: '${aws_cognito_user_pool_client.client.id}',  
      loginWith: {
        email: true,
      },
    }
  },
  API: {      
    baseUrl: '${aws_apigatewayv2_api.http_api.api_endpoint}' // API GATEWAY
              
  }
};

export default awsConfig;
//***************************config file ends here ****************************************
EOF
}

resource "terraform_data" "build_and_upload" {
  triggers_replace = {
    always_run = timestamp()
  }
  
  depends_on = [
    local_file.example
  ]

  provisioner "local-exec" {
    command = "bash ${path.module}/application-code/data/build-and-upload.sh"
    
  }
}