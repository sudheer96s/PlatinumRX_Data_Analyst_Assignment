def remove_duplicates(input_string):
    result = ""
    for char in input_string:
        if char not in result:
            result += char
    return result

if __name__ == "__main__":
    user_string = input("Enter a string: ")
    unique_string = remove_duplicates(user_string)
    print("String after removing duplicates:", unique_string)
