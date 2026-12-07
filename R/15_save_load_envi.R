### save_Rdata()
### Input:  none.
### Output: saves the whole workspace to 12_SavingData.RData (no return value).
save_Rdata<- function()
{
  save.image("12_SavingData.RData")
}