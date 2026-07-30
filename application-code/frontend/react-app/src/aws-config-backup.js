//  ********** config file starts here ***************************************
// aws-config.js
const awsConfig = {
  Auth: {
    Cognito: {  
      userPoolId: 'ap-south-1_dT5YhxxFg', 
      userPoolClientId: '30sebq9b29io1e2n0tbprsir19',  
      loginWith: {
        email: true,
      },
    }
  },
  API: {      
    baseUrl: 'https://t2losjz0jj.execute-api.ap-south-1.amazonaws.com' // API GATEWAY
              
  }
};

export default awsConfig;
//***************************config file ends here ****************************************
