def convert_minutes(total_minutes):
    hours = total_minutes // 60
    minutes = total_minutes % 60

    if hours > 1:
        return f"{hours} hrs {minutes} minutes"
    elif hours == 1:
        return f"{hours} hr {minutes} minutes"
    else:
        return f"{minutes} minutes"

if __name__ == "__main__":
    try:
        user_input = int(input("Enter total minutes: "))
        print("Converted:", convert_minutes(user_input))
    except ValueError:
        print("Please enter a valid number of minutes.")


