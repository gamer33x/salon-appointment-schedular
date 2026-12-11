#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

# Main screen function.
MAIN() {
    if [[ $1 ]]
    then
        echo -e "\n$1"
    fi
    echo -e "\nWelcome to our salon (Please choose a service by entering a number before it).\n"
    SERVICE
}

# Service function.
SERVICE() {
    echo "$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")" | while IFS="|" read SERVICE_ID SERVICE_NAME
    do
        echo "$SERVICE_ID) $SERVICE_NAME"
    done

    read SERVICE_ID_SELECTED

    # if input is not a number.
    if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then
        MAIN "Please enter a number"
    else
        SERVICE_NAME="$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")"

        # if service_id not found.
        if [[ -z $SERVICE_NAME ]]
        then
            MAIN "Please enter a valid service"
        else
            # if service_id is valid
            echo -e "\nEnter your phone number."
            read CUSTOMER_PHONE

            CUSTOMER_NAME="$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")"

            # if phone no doesn't exist
            if [[ -z $CUSTOMER_NAME ]]
            then
                echo -e "\nEnter your name."
                read CUSTOMER_NAME
                INSERT_CUSTOMER="$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")"
            fi

            echo -e "\nEnter timing"
            read SERVICE_TIME

            CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")"
            APPOINTMENT_RESULT="$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")"

            echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
            EXIT
        fi
    fi
}

# Exit function.
EXIT() {
    echo "Thanks for visiting."
    exit 0
}

MAIN
