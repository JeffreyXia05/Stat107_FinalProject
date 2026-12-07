### find_gravity(df)
### Input:  df with columns pl_bmasse and pl_rade (Earth = 1).
### Output: df with a new pl_gravity column; NA if mass or radius is missing.
find_gravity <- function(df) ###add gravity to the data frame passed
{
  n_obs <- nrow(df)
  index <- rep(0, n_obs)
  
  for ( i in 1:nrow(df) )
  {
    obs <- df[i,]
    if ( is.na(obs["pl_bmasse"]) == FALSE && obs["pl_bmasse"] != 0 && obs["pl_rade"] != 0 && is.na(obs["pl_rade"]) == FALSE)
    {
      df[i, 'pl_gravity'] <- 5.514 * (obs["pl_bmasse"] / obs["pl_rade"]^2)
    }
  }
  return(df)
}
