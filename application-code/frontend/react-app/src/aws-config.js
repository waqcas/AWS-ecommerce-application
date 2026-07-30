//  ********** config file starts here ***************************************
// aws-config.js
const awsConfig = {
  Auth: {
    Cognito: {  
      userPoolId: 'ap-south-1_R4ftJA3Qt', 
      userPoolClientId: '7eto7erttosfe7n8l0lq9eucp',  
      loginWith: {
        email: true,
      },
    }
  },
  API: {      
    baseUrl: 'https://mr27ces12a.execute-api.ap-south-1.amazonaws.com' // API GATEWAY
              
  }
};

export default awsConfig;
//***************************config file ends here ****************************************
