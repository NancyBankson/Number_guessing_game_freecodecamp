#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
echo Enter your username:
read USERNAME;
# get user data
USERNAME_RESULT=$($PSQL "SELECT * FROM number_guess WHERE username='$USERNAME'")
if [[ -z $USERNAME_RESULT ]]
then
  echo Welcome, $USERNAME! It looks like this is your first time here.
  ADD_USER_RESULT=$($PSQL "INSERT INTO number_guess (username) VALUES ('$USERNAME')")
  if [[ $ADD_USER_RESULT == "INSERT 0 1" ]]
  then
    USER_ID=$($PSQL "SELECT user_id FROM number_guess ORDER BY user_id DESC LIMIT 1")
    GAMES_PLAYED=0
    BEST_GAME=0
  fi
else
  IFS='|' read -r USER_ID USERNAME GAMES_PLAYED BEST_GAME <<< "$USERNAME_RESULT"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
# get guess
echo Guess the secret number between 1 and 1000:
read GUESS
CURRENT_GUESSES=0
# if guess is not an integer
while [[ ! $GUESS =~ ^[0-9]+$ ]]
do
  echo That is not an integer, guess again:
  read GUESS
done
# if guess is not correct
while [[ ! $GUESS = $SECRET_NUMBER ]]
do
  # if guess is too low
  if [[ $GUESS < $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  # if guess is too high
  # elif [[ $GUESS > $SECRET_NUMBER ]]
  else
    echo "It's lower than that, guess again:"
  fi
  ((CURRENT_GUESSES++))
  read GUESS
done
# if guess is correct
((CURRENT_GUESSES++))
((GAMES_PLAYED++))
if [[ $BEST_GAME = 0 ]] || [[ $CURRENT_GUESSES < $BEST_GAME ]]
then 
  BEST_GAME=$CURRENT_GUESSES
fi
echo "You guessed it in $CURRENT_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
NEW_DATA=$($PSQL "UPDATE number_guess SET games_played = $GAMES_PLAYED, best_game = $BEST_GAME WHERE user_id = $USER_ID")
