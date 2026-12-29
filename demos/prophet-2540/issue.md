Original: https://github.com/meta/prophet/issues/2540

# While adding regressor receiving error message: TypeError: ufunc 'isnan' not supported for the input types

The datatype of the regressor in the dataframe is 'int', still receiving the error. Also, I think the error is while creating predict_seasonal_components in the forecaster.py
Can anyone please help me in resolving this?

![image](https://github.com/facebook/prophet/assets/85945846/426cf8c6-c0fb-4525-bfd5-16fa3ebb3acb)

