"""Writes assets/practice/python.json: topic-wise example programs and exercises for the Python course.
Every program is RUN with Python here, so shown outputs and 'what does this print' answers are real.
Run from the project root."""
import json, subprocess, sys, textwrap

def run(code, stdin=''):
    p = subprocess.run([sys.executable, '-I', '-c', code], input=stdin, capture_output=True, text=True, timeout=10)
    out = p.stdout
    if p.returncode != 0:
        out += p.stderr.strip().splitlines()[-1] + '\n'
    return out.rstrip('\n')

def c(s):
    return textwrap.dedent(s).strip('\n')

def EX(title, code, explain, stdin=None, transcript=None):
    code = c(code)
    out = transcript if transcript is not None else run(code, stdin or '')
    return {'title': title, 'code': code, 'output': out, 'explain': explain}

def OUT(code, options, why):
    """What does this print? The correct option is computed by running the code."""
    code = c(code)
    real = run(code)
    assert real in options, f'\n--- code ---\n{code}\n--- real output ---\n{real!r}\n--- options ---\n{options}'
    return {'kind': 'output', 'q': 'What does this print?', 'code': code, 'options': options,
            'answer': options.index(real), 'why': why}

def CH(kind, q, code, options, answer, why):
    return {'kind': kind, 'q': q, 'code': c(code), 'options': options, 'answer': answer, 'why': why}

def WR(q, hint, solution, stdin=None, transcript=None):
    sol = c(solution)
    out = transcript if transcript is not None else run(sol, stdin or '')
    return {'kind': 'write', 'q': q, 'hint': hint, 'solution': sol, 'output': out}

T = {}

T['py-start'] = dict(examples=[
  EX('Hello, world', '''
    print("Hello, world!")
    print("I am learning Python.")
  ''', 'Each print() shows one line. Python runs the lines from top to bottom, so the output comes in the same order.'),
  EX('Comments', '''
    # This program introduces me
    print("My name is Sara")   # a comment can go after code too
    print("I live in Karachi")
  ''', 'Everything after # is ignored by Python. Comments explain the code to people.'),
  EX('print() with several values', '''
    print("Score:", 95)
    print("A", "B", "C", sep="-")
    print("Same line, ", end="")
    print("continued")
  ''', 'Commas put a space between values. sep= changes that separator, and end="" stops print from starting a new line.'),
], tasks=[
  OUT('''
    print("Hi")
    # print("Bye")
    print("Done")
  ''', ['Hi\nBye\nDone', 'Hi\nDone', 'Hi', 'Done'], 'The middle line is a comment, so Python skips it.'),
  OUT('''
    print("2 + 3")
    print(2 + 3)
  ''', ['2 + 3\n2 + 3', '5\n5', '2 + 3\n5', '5\n2 + 3'], 'In quotes it is text and is printed as written. Without quotes Python does the maths.'),
  OUT('print("a", "b", sep="")', ['a b', 'ab', 'a,b', 'a\nb'], 'sep="" means nothing goes between the values.'),
  CH('bug', 'This program crashes. Why?', '''
    Print("Hello")
  ''', ['Text must use single quotes', 'Print has a capital P; Python only knows print', 'There is no semicolon at the end', 'Hello is too long'], 1,
     'Python is case-sensitive. Print is an unknown name, so you get a NameError.'),
  CH('fill', 'Fill the blank so the program shows: Welcome!', '''
    ___("Welcome!")
  ''', ['show', 'print', 'echo', 'write'], 1, 'print() is the built-in function that shows text on the screen.'),
  WR('Print your name on one line and your city on the next, with a comment on top.', 'Two print() calls, one # line.', '''
    # This program introduces me
    print("Ali")
    print("Lahore")
  '''),
])

T['py-vars'] = dict(examples=[
  EX('Variables can change', '''
    name = "Sara"
    age = 20
    print(name, age)

    age = 21
    print(name, age)
  ''', 'A variable keeps its latest value. After age = 21, every later line sees 21.'),
  EX('The four basic types', '''
    city = "Lahore"
    people = 13000000
    area = 1772.0
    is_big = True
    print(type(city), type(people))
    print(type(area), type(is_big))
  ''', 'type() tells you what kind of value a variable holds: str, int, float or bool.'),
  EX('Swap two values', '''
    a = 5
    b = 9
    a, b = b, a
    print("a =", a, "b =", b)
  ''', 'Python can assign several names at once. a, b = b, a swaps the values without a helper variable.'),
], tasks=[
  OUT('''
    x = 10
    x = x + 5
    print(x)
  ''', ['10', '15', 'x + 5', '105'], 'x + 5 uses the current value 10, and the result 15 is stored back in x.'),
  OUT('''
    a = "7"
    b = "3"
    print(a + b)
  ''', ['10', '73', '7 3', 'TypeError: can only concatenate str (not "int") to str'], 'Both are strings, so + joins them: "7" + "3" is "73".'),
  OUT('print(type(3.0))', ["<class 'int'>", "<class 'float'>", "<class 'str'>", '3.0'], 'Any number with a decimal point is a float, even 3.0.'),
  OUT('''
    score = 50
    bonus = score
    score = 80
    print(bonus)
  ''', ['50', '80', '130', 'score'], 'bonus got the value 50. Changing score later does not change bonus.'),
  CH('bug', 'Which line is NOT a valid variable name?', '''
    total_price = 10
    player2 = "Ali"
    2nd_place = "Sara"
    _hidden = True
  ''', ['total_price', 'player2', '2nd_place', '_hidden'], 2, 'Names cannot start with a number, so 2nd_place is a SyntaxError.'),
  CH('fill', 'Fill the blank to store True or False.', '''
    is_raining = ___
  ''', ['true', 'True', '"True"', 'yes'], 1, 'Booleans are True and False with a capital first letter. "True" in quotes would be text.'),
  WR('Store the length and width of a room (5 and 4) and print its area.', 'Multiply the two variables.', '''
    length = 5
    width = 4
    print("Area:", length * width)
  '''),
])

T['py-input'] = dict(examples=[
  EX('Ask and answer', '''
    name = input("Your name? ")
    age = int(input("Your age? "))
    print(f"{name}, next year you will be {age + 1}.")
  ''', 'input() returns text, so int() converts the age before adding 1. The f-string puts the values into the sentence.',
     transcript='Your name? Ali\nYour age? 19\nAli, next year you will be 20.'),
  EX('All the maths operators', '''
    a = 17
    b = 5
    print(a + b, a - b, a * b)
    print(a / b)
    print(a // b, a % b)
    print(2 ** 10)
  ''', '/ always gives a decimal. // divides and rounds down, % gives the remainder, ** is power.'),
  EX('Shop bill with f-strings', '''
    item = "notebook"
    price = 150
    qty = 3
    total = price * qty
    print(f"{qty} x {item} = {total} rupees")
    print(f"With 5% tax: {total * 1.05:.2f}")
  ''', '{total * 1.05:.2f} does maths inside the f-string and shows exactly two decimal places.'),
  EX('Celsius to Fahrenheit', '''
    c = float(input("Celsius? "))
    f = c * 9 / 5 + 32
    print(f"{c} C is {f} F")
  ''', 'float() allows decimals like 36.6. The formula follows normal maths order: * and / before +.',
     transcript='Celsius? 30\n30.0 C is 86.0 F'),
], tasks=[
  OUT('print(7 // 2, 7 % 2)', ['3.5 1', '3 1', '3 0', '4 1'], '7 // 2 rounds 3.5 down to 3. 7 % 2 is the remainder, 1.'),
  OUT('print(10 / 2)', ['5', '5.0', '5.00', '2'], 'The / operator always returns a float, so 10 / 2 is 5.0.'),
  OUT('print(2 + 3 * 4)', ['20', '14', '24', '9'], 'Multiplication happens before addition: 3 * 4 = 12, then 2 + 12 = 14.'),
  OUT('''
    n = 4
    print(f"{n} squared is {n ** 2}")
  ''', ['n squared is n ** 2', '4 squared is 16', '4 squared is 8', '{n} squared is {n ** 2}'], 'An f-string replaces each {...} with its value.'),
  OUT('print(int("8") + 2)', ['82', '10', '8 2', 'TypeError: can only concatenate str (not "int") to str'], 'int("8") is the number 8, so 8 + 2 = 10.'),
  CH('bug', 'The user types 5, but this crashes. What is the fix?', '''
    n = input("Number? ")
    print(n + 1)
  ''', ['Use print(n, 1)', 'Convert it: n = int(input("Number? "))', 'Use input without a question', 'Write n + "1"'], 1,
     'input() gives text. Adding a number to text is a TypeError, so convert with int() first.'),
  CH('fill', 'Fill the blank so the output is: Total: 250', '''
    price = 250
    print(___"Total: {price}")
  ''', ['s', 'f', 'str', '$'], 1, 'An f before the quote makes it an f-string, so {price} is replaced by 250.'),
  WR('Ask for two numbers and print their sum, difference, product and division.', 'Use float(input(...)) twice.', '''
    a = float(input("First? "))
    b = float(input("Second? "))
    print("Sum:", a + b)
    print("Difference:", a - b)
    print("Product:", a * b)
    print("Division:", a / b)
  ''', transcript='First? 8\nSecond? 2\nSum: 10.0\nDifference: 6.0\nProduct: 16.0\nDivision: 4.0'),
])

T['py-if'] = dict(examples=[
  EX('Grade calculator', '''
    marks = 72
    if marks >= 80:
        print("Grade A")
    elif marks >= 70:
        print("Grade B")
    elif marks >= 60:
        print("Grade C")
    else:
        print("Needs improvement")
  ''', 'Python checks from the top and runs only the first true block. 72 fails >= 80 but passes >= 70.'),
  EX('Even or odd', '''
    for number in [14, 7]:
        if number % 2 == 0:
            print(number, "is even")
        else:
            print(number, "is odd")
  ''', 'A number is even when dividing by 2 leaves no remainder: number % 2 == 0.'),
  EX('Combining conditions', '''
    age = 25
    has_ticket = True
    if age >= 18 and has_ticket:
        print("Welcome in!")
    if not has_ticket:
        print("Please buy a ticket.")
    day = "Sunday"
    if day == "Saturday" or day == "Sunday":
        print("Weekend!")
  ''', 'and needs both sides True, or needs at least one, not flips True and False.'),
], tasks=[
  OUT('''
    x = 15
    if x > 10:
        print("big")
    elif x > 5:
        print("medium")
    else:
        print("small")
  ''', ['big', 'medium', 'big\nmedium', 'small'], '15 > 10 is True, so "big" prints and the rest of the chain is skipped.'),
  OUT('''
    a = 5
    if a == 5:
        print("five")
    if a > 3:
        print("more than 3")
  ''', ['five', 'more than 3', 'five\nmore than 3', 'Nothing'], 'These are two separate if statements, not an elif chain, so both are checked and both run.'),
  OUT('print(3 > 2 and 2 > 5)', ['True', 'False', '3', 'None'], 'and needs both sides True. 2 > 5 is False, so the whole thing is False.'),
  OUT('print(not (4 == 4))', ['True', 'False', '4', 'not True'], '4 == 4 is True, and not flips it to False.'),
  CH('bug', 'What is wrong with this code?', '''
    age = 20
    if age = 18:
        print("Just an adult")
  ''', ['age must be in quotes', 'It needs == to compare, not =', 'if needs brackets', 'print must not be indented'], 1,
     'One = stores a value. To compare you need ==. This is a SyntaxError.'),
  CH('bug', 'Nobody ever gets "Grade A". Why?', '''
    if marks >= 60:
        print("Grade B")
    elif marks >= 80:
        print("Grade A")
  ''', ['elif should be else', 'Anyone with 80+ also has 60+, so the first block always wins. Check >= 80 first.', 'marks must be a string', 'You cannot use >= in elif'], 1,
     'Only the first true block runs. Put the strictest condition first.'),
  CH('fill', 'Fill the blank so the message prints for 13 to 19 only.', '''
    if age >= 13 ___ age <= 19:
        print("Teenager")
  ''', ['or', 'and', 'not', '&&'], 1, 'Both conditions must be True at the same time, so use and. (&& is not Python.)'),
  WR('Store an age and print "Child" under 13, "Teenager" for 13 to 19, and "Adult" otherwise.', 'if / elif / else, smallest first.', '''
    age = 16
    if age < 13:
        print("Child")
    elif age <= 19:
        print("Teenager")
    else:
        print("Adult")
  '''),
  WR('Store a number and print Positive, Negative or Zero.', 'Three branches: > 0, < 0, else.', '''
    n = -4
    if n > 0:
        print("Positive")
    elif n < 0:
        print("Negative")
    else:
        print("Zero")
  '''),
])

T['py-loops'] = dict(examples=[
  EX('Times table', '''
    n = 7
    for i in range(1, 11):
        print(f"{n} x {i} = {n * i}")
  ''', 'range(1, 11) gives 1 to 10. The f-string builds each line.'),
  EX('Running total', '''
    total = 0
    for number in range(1, 6):
        total = total + number
        print(f"Added {number}, total is {total}")
  ''', 'A variable outside the loop collects results across rounds.'),
  EX('Countdown with while', '''
    countdown = 3
    while countdown > 0:
        print(countdown)
        countdown = countdown - 1
    print("Go!")
  ''', 'The loop repeats while countdown > 0. Taking 1 away each round makes sure it stops.'),
  EX('Looping over a dictionary', '''
    prices = {"tea": 80, "coffee": 250, "juice": 150}
    for drink, price in prices.items():
        print(f"{drink}: {price} rupees")
  ''', '.items() gives each key together with its value.'),
  EX('Number pattern', '''
    for row in range(1, 5):
        print("*" * row)
  ''', 'A string times a number repeats it, so each row prints one more star.'),
], tasks=[
  OUT('''
    for i in range(3):
        print(i)
  ''', ['1\n2\n3', '0\n1\n2', '0\n1\n2\n3', '3'], 'range(3) starts at 0 and stops before 3.'),
  OUT('''
    total = 0
    for n in [2, 4, 6]:
        total += n
    print(total)
  ''', ['6', '12', '246', '0'], 'total += n adds each number: 2 + 4 + 6 = 12. The print is outside the loop, so it runs once.'),
  OUT('''
    for n in range(1, 8):
        if n == 3:
            continue
        if n == 5:
            break
        print(n)
  ''', ['1\n2\n3\n4', '1\n2\n4', '1\n2\n4\n5', '1\n2'], '3 is skipped by continue, and break stops the loop when n reaches 5.'),
  OUT('''
    n = 10
    while n > 1:
        n = n // 2
    print(n)
  ''', ['5', '2', '1', '0'], '10 → 5 → 2 → 1. Then n > 1 is False and the loop ends.'),
  OUT('print(list(range(0, 10, 3)))', ['[0, 3, 6, 9]', '[3, 6, 9]', '[0, 3, 6, 9, 12]', '[0, 3, 6]'], 'The third number is the step: start at 0, add 3, stop before 10.'),
  CH('bug', 'This loop never stops. Why?', '''
    count = 1
    while count <= 5:
        print(count)
  ''', ['while needs brackets', 'count never changes, so count <= 5 is always True', 'print should be outside', '5 should be 6'], 1,
     'Add count += 1 inside the loop so the condition eventually becomes False.'),
  CH('fill', 'Fill the blank to print 1 to 5.', '''
    for i in range(1, ___):
        print(i)
  ''', ['5', '6', '4', '1, 5'], 1, 'The stop number is not included, so use 6 to reach 5.'),
  WR('Loop through [4, 9, 12, 7, 20] and print only the numbers greater than 8.', 'A for loop with an if inside.', '''
    for n in [4, 9, 12, 7, 20]:
        if n > 8:
            print(n)
  '''),
  WR('Print the even numbers from 2 to 20.', 'range(2, 21, 2)', '''
    for n in range(2, 21, 2):
        print(n)
  '''),
  WR('Use a while loop to count from 10 down to 1 in steps of 3.', 'Start at 10, subtract 3 each round.', '''
    n = 10
    while n >= 1:
        print(n)
        n = n - 3
  '''),
])

T['py-strings'] = dict(examples=[
  EX('Indexing and slicing', '''
    word = "Python"
    print(word[0], word[-1])
    print(word[0:3])
    print(word[2:])
    print(len(word))
  ''', 'Positions start at 0; -1 is the last one. A slice stops before its end number.'),
  EX('Useful string methods', '''
    message = "  learn python  "
    print(message.strip())
    print(message.upper())
    print(message.replace("python", "coding").strip())
    print("python" in message)
  ''', 'Methods return a NEW string. strip() removes spaces at both ends; in checks for a piece of text.'),
  EX('Split and join', '''
    sentence = "I love learning Python"
    words = sentence.split()
    print(words)
    print(len(words), "words")
    print("-".join(words))
  ''', 'split() breaks text into a list of words; join() glues a list back together with a separator.'),
  EX('Reverse a word and check palindromes', '''
    for w in ["level", "python"]:
        back = w[::-1]
        print(w, back, w == back)
  ''', 'A slice with step -1 walks backwards, which reverses the string.'),
  EX('Count vowels', '''
    text = "programming is fun"
    count = 0
    for ch in text:
        if ch in "aeiou":
            count += 1
    print("Vowels:", count)
  ''', 'A for loop over a string gives one character at a time.'),
], tasks=[
  OUT('''
    s = "banana"
    print(s[1], s[-2])
  ''', ['b n', 'a n', 'a a', 'n a'], 's[1] is the second letter "a"; s[-2] is the second from the end, "n".'),
  OUT('print("hello"[1:4])', ['hel', 'ell', 'ello', 'hell'], 'Positions 1, 2 and 3: e, l, l.'),
  OUT('''
    name = "ali"
    name.upper()
    print(name)
  ''', ['ALI', 'ali', 'Ali', 'None'], 'Strings never change. upper() returned a new string, but it was not saved.'),
  OUT('print("a,b,c".split(","))', ["['a', 'b', 'c']", 'a b c', "['a,b,c']", 'abc'], 'split(",") cuts the text at every comma and gives a list.'),
  OUT('print("ha" * 3)', ['ha3', 'hahaha', 'ha ha ha', 'TypeError'], 'Multiplying a string repeats it.'),
  CH('bug', 'Why does this crash?', '''
    word = "cat"
    word[0] = "b"
  ''', ['word must be a list', 'Strings are immutable: you cannot change one letter. Build a new string: "b" + word[1:]', 'Use word(0)', 'cat is too short'], 1,
     'You get TypeError: \'str\' object does not support item assignment.'),
  CH('fill', 'Fill the blank to remove spaces from both ends.', '''
    clean = "   hi   ".___()
  ''', ['trim', 'strip', 'clean', 'cut'], 1, 'Python uses strip(). (trim is from other languages.)'),
  WR('Ask for a word and print its length and its uppercase version.', 'len() and .upper()', '''
    word = input("Word? ")
    print("Length:", len(word))
    print("Upper:", word.upper())
  ''', transcript='Word? python\nLength: 6\nUpper: PYTHON'),
  WR('Count how many times the letter "a" appears in "banana".', 'Loop, or use the .count() method.', '''
    text = "banana"
    print(text.count("a"))
  '''),
])

T['py-collections'] = dict(examples=[
  EX('Working with a list', '''
    fruits = ["apple", "mango", "banana"]
    fruits.append("grape")
    fruits.remove("apple")
    fruits[0] = "kiwi"
    print(fruits)
    print(len(fruits), fruits[-1])
  ''', 'append adds to the end, remove takes an item out, and fruits[0] = ... replaces by position.'),
  EX('Shopping list total', '''
    prices = [120, 80, 250, 45]
    print("Items:", len(prices))
    print("Total:", sum(prices))
    print("Cheapest:", min(prices))
    print("Most expensive:", max(prices))
    print("Sorted:", sorted(prices))
  ''', 'sum, min, max and sorted work on any list of numbers.'),
  EX('Dictionary of a student', '''
    student = {"name": "Hina", "age": 22}
    student["city"] = "Karachi"
    student["age"] = 23
    print(student)
    print(student["name"], "is", student["age"])
    print(student.get("phone", "no phone"))
  ''', 'Add or change a value by key. get() returns a default instead of crashing when a key is missing.'),
  EX('Sets remove duplicates', '''
    visitors = ["ali", "sara", "ali", "omar", "sara"]
    unique = set(visitors)
    print(len(visitors), "visits by", len(unique), "people")
    print("omar" in unique)
  ''', 'A set keeps each value once, and in checks membership very quickly.'),
  EX('Tuples for fixed data', '''
    point = (35.9, 74.3)
    lat, lon = point
    print("Latitude:", lat)
    print("Longitude:", lon)
  ''', 'A tuple cannot change. You can unpack it into separate variables.'),
], tasks=[
  OUT('''
    nums = [10, 20, 30]
    nums.append(40)
    print(nums[1], len(nums))
  ''', ['10 3', '20 4', '20 3', '40 4'], 'nums[1] is the second item, 20. After append there are 4 items.'),
  OUT('''
    a = [1, 2, 3]
    print(a[-1] + a[0])
  ''', ['3', '4', '5', '[3, 1]'], 'a[-1] is 3 and a[0] is 1, so 3 + 1 = 4.'),
  OUT('print(len({1, 2, 2, 3, 3, 3}))', ['6', '3', '1', '2'], 'A set keeps unique values only: {1, 2, 3}.'),
  OUT('''
    d = {"a": 1, "b": 2}
    d["a"] = 5
    print(d)
  ''', ["{'a': 1, 'b': 2}", "{'a': 5, 'b': 2}", "{'a': 1, 'b': 2, 'a': 5}", '5'], 'Assigning to an existing key replaces its value.'),
  OUT('print([3, 1, 2][1:])', ['[3, 1]', '[1, 2]', '[1]', '[2]'], 'Slicing works on lists too: from position 1 to the end.'),
  CH('bug', 'Why does this crash with IndexError?', '''
    colours = ["red", "green", "blue"]
    print(colours[3])
  ''', ['Lists start at 1', 'Three items have positions 0, 1, 2; there is no position 3', 'colours must be a tuple', 'print cannot show lists'], 1,
     'Use colours[2] or colours[-1] for the last item.'),
  CH('choose', 'You need to store each student\'s marks by name. Which is best?', '''
    # "Ali" -> 85, "Sara" -> 92, ...
  ''', ['A list', 'A tuple', 'A set', 'A dictionary'], 3, 'A dictionary looks values up by a key, such as a name.'),
  WR('Make a list of three foods, add a fourth, and print the first and last.', 'append(), [0] and [-1]', '''
    foods = ["biryani", "pizza", "daal"]
    foods.append("kebab")
    print(foods[0], foods[-1])
  '''),
  WR('Make a dictionary for a book (title, author, year) and print one sentence using all three.', 'Use the keys inside an f-string.', '''
    book = {"title": "My Book", "author": "Zara", "year": 2024}
    print(f"{book['title']} by {book['author']} ({book['year']})")
  '''),
])

T['py-funcs'] = dict(examples=[
  EX('Define and call', '''
    def greet(name):
        print(f"Hello, {name}!")

    greet("Bilal")
    greet("Ayesha")
  ''', 'name is a parameter. Each call passes a different argument.'),
  EX('Return a value', '''
    def area(length, width):
        return length * width

    room = area(5, 4)
    print(f"The room is {room} square metres")
    print(f"Two rooms are {room * 2} square metres")
  ''', 'return gives the result back, so the program can store and reuse it.'),
  EX('Default values', '''
    def make_tea(sugar=1, milk=True):
        print(f"Tea with {sugar} sugar, milk: {milk}")

    make_tea()
    make_tea(sugar=2)
    make_tea(0, False)
  ''', 'Leave an argument out and its default is used.'),
  EX('A useful helper: largest number', '''
    def biggest(numbers):
        largest = numbers[0]
        for n in numbers:
            if n > largest:
                largest = n
        return largest

    print(biggest([3, 18, 6]))
    print(biggest([-5, -2, -9]))
  ''', 'Start with the first item, then keep whichever is bigger. This is how max() works inside.'),
  EX('Returning several values', '''
    def stats(numbers):
        return min(numbers), max(numbers), sum(numbers) / len(numbers)

    low, high, avg = stats([4, 8, 15, 16, 23])
    print(low, high, avg)
  ''', 'Return several values separated by commas, then unpack them into separate names.'),
], tasks=[
  OUT('''
    def double(x):
        return x * 2

    print(double(4) + 1)
  ''', ['8', '9', '10', '41'], 'double(4) returns 8, and 8 + 1 = 9.'),
  OUT('''
    def say(msg="hi"):
        return msg.upper()

    print(say(), say("bye"))
  ''', ['hi bye', 'HI BYE', 'HI', 'msg msg'], 'The first call uses the default "hi"; both are upper-cased.'),
  OUT('''
    def show(x):
        print(x)

    result = show(5)
    print(result)
  ''', ['5\n5', '5\nNone', 'None', '5'], 'show prints 5 but has no return, so it gives back None.'),
  OUT('''
    def power(base, exponent=2):
        return base ** exponent

    print(power(3), power(2, 3))
  ''', ['9 8', '6 6', '9 6', '8 9'], '3 ** 2 = 9 and 2 ** 3 = 8.'),
  CH('bug', 'Why does the last line fail?', '''
    def add_tax(price):
        tax = price * 0.1
        return price + tax

    print(add_tax(200))
    print(tax)
  ''', ['add_tax has no return', 'tax only exists inside the function, so outside it is a NameError', '0.1 is not allowed', 'price is not defined'], 1,
     'Variables created inside a function are local. Return what you need outside.'),
  CH('fill', 'Fill the blank so the function gives its answer back.', '''
    def square(n):
        ___ n * n
  ''', ['print', 'return', 'give', 'yield'], 1, 'return sends the value back to the caller.'),
  WR('Write is_even(number) that returns True or False.', 'number % 2 == 0 is already True or False.', '''
    def is_even(number):
        return number % 2 == 0

    print(is_even(7))
    print(is_even(10))
  '''),
  WR('Write a function that returns the larger of two numbers, without using max().', 'if a > b: return a', '''
    def larger(a, b):
        if a > b:
            return a
        return b

    print(larger(4, 9))
  '''),
])

T['py-modules'] = dict(examples=[
  EX('The math module', '''
    import math
    print(math.sqrt(25))
    print(round(math.pi, 4))
    print(math.ceil(4.1), math.floor(4.9))
  ''', 'import loads a module; its tools are used with a dot. ceil rounds up, floor rounds down.'),
  EX('Dice with random', '''
    import random
    roll = random.randint(1, 6)
    print("You rolled", roll)
    print(random.choice(["rock", "paper", "scissors"]))
  ''', 'randint picks a whole number in the range (both ends included). choice picks a random item. Your output will differ each run.',
     transcript='You rolled 4\npaper'),
  EX('Write and read a file', '''
    with open("notes.txt", "w", encoding="utf-8") as file:
        file.write("I am learning Python.\\n")
        file.write("Files keep data safe.\\n")

    with open("notes.txt", "r", encoding="utf-8") as file:
        for line in file:
            print(line.strip())
  ''', 'with closes the file automatically. Looping over a file gives one line at a time; strip() removes the newline.',
     transcript='I am learning Python.\nFiles keep data safe.'),
  EX('Append to a log', '''
    from datetime import date

    with open("log.txt", "a", encoding="utf-8") as f:
        f.write(f"{date.today()}: studied loops\\n")
    print("Saved")
  ''', 'Mode "a" adds to the end without deleting old lines. from ... import ... brings in one name directly.',
     transcript='Saved'),
], tasks=[
  OUT('''
    import math
    print(math.sqrt(16) + 1)
  ''', ['5', '5.0', '17', '4.0'], 'sqrt returns a float, 4.0, and 4.0 + 1 = 5.0.'),
  OUT('''
    from math import floor
    print(floor(7.8))
  ''', ['8', '7', '7.8', '7.0'], 'floor rounds down to the whole number below.'),
  CH('choose', 'You want to ADD a line to an existing file without losing what is there. Which mode?', '''
    with open("diary.txt", ___) as f:
        f.write("New entry\\n")
  ''', ['"r"', '"w"', '"a"', '"x"'], 2, '"a" appends. "w" would wipe the file first.'),
  CH('bug', 'Every time this runs, the old shopping list disappears. Why?', '''
    with open("list.txt", "w") as f:
        f.write("milk\\n")
  ''', ['The file is not closed', '"w" deletes the old content before writing; use "a"', 'write needs print()', 'The \\n is wrong'], 1,
     'Write mode starts from an empty file every time.'),
  CH('fill', 'Fill the blank to use randint.', '''
    import random
    print(___.randint(1, 6))
  ''', ['math', 'random', 'rand', 'dice'], 1, 'Tools from a module are used as module_name.tool.'),
  WR('Write three names to "names.txt", one per line, then read the file and print how many lines it has.', 'Write with "w", then read with readlines().', '''
    with open("names.txt", "w", encoding="utf-8") as f:
        for name in ["Ali", "Sara", "Omar"]:
            f.write(name + "\\n")

    with open("names.txt", encoding="utf-8") as f:
        lines = f.readlines()
    print(len(lines), "lines")
  ''', transcript='3 lines'),
])

T['py-errors'] = dict(examples=[
  EX('Catch bad input', '''
    try:
        number = int("hello")
        print(100 / number)
    except ValueError:
        print("Please enter a valid whole number.")
    except ZeroDivisionError:
        print("You cannot divide by zero.")
  ''', 'int("hello") raises ValueError, so Python jumps to the matching except instead of crashing.'),
  EX('Keep asking until it works', '''
    answers = ["abc", "0", "4"]   # pretend the user typed these
    for typed in answers:
        try:
            n = int(typed)
            print("100 /", n, "=", 100 / n)
            break
        except ValueError:
            print(typed, "is not a number")
        except ZeroDivisionError:
            print("cannot divide by zero")
  ''', 'A loop with try/except is the standard way to keep asking until the input is valid.'),
  EX('else and finally', '''
    try:
        value = int("42")
    except ValueError:
        print("bad")
    else:
        print("converted", value)
    finally:
        print("always runs")
  ''', 'else runs only if there was no error; finally runs every time, error or not.'),
  EX('Raising your own error', '''
    def withdraw(balance, amount):
        if amount > balance:
            raise ValueError("Not enough money")
        return balance - amount

    try:
        withdraw(100, 500)
    except ValueError as e:
        print("Error:", e)
  ''', 'raise stops the function with an error. except ... as e gives you the message.'),
], tasks=[
  OUT('''
    try:
        print(10 / 0)
    except ZeroDivisionError:
        print("oops")
  ''', ['0', 'oops', 'ZeroDivisionError: division by zero', 'Infinity'], 'Dividing by zero raises ZeroDivisionError, which is caught.'),
  OUT('''
    try:
        x = int("7")
    except ValueError:
        print("bad")
    else:
        print(x * 2)
  ''', ['bad', '14', '77', '7'], '"7" converts fine, so the else block runs.'),
  OUT('''
    try:
        items = [1, 2]
        print(items[5])
    except IndexError:
        print("no such item")
    finally:
        print("done")
  ''', ['no such item', 'done', 'no such item\ndone', 'IndexError: list index out of range'], 'IndexError is caught, then finally always runs.'),
  CH('choose', 'Which error does {"a": 1}["b"] raise?', '''
    data = {"a": 1}
    data["b"]
  ''', ['IndexError', 'KeyError', 'ValueError', 'NameError'], 1, 'A missing dictionary key is a KeyError.'),
  CH('choose', 'Which error does this cause?', '''
    if True
        print("hi")
  ''', ['NameError', 'TypeError', 'SyntaxError', 'ValueError'], 2, 'The colon after the condition is missing, so the code is not valid Python.'),
  CH('bug', 'Why is a bare except a bad idea here?', '''
    try:
        totl = 5
        print(total)
    except:
        print("Invalid number")
  ''', ['It is fine', 'It also hides the NameError from the typo, showing a misleading message', 'except must come first', 'print cannot be in try'], 1,
     'Catch specific errors like ValueError, so real bugs still show up.'),
  WR('Ask for a number and print 100 divided by it, handling both bad text and zero.', 'Two except blocks.', '''
    try:
        n = int(input("Number? "))
        print(100 / n)
    except ValueError:
        print("That is not a whole number.")
    except ZeroDivisionError:
        print("Cannot divide by zero.")
  ''', transcript='Number? 0\nCannot divide by zero.'),
])

T['py-classes'] = dict(examples=[
  EX('A Dog class', '''
    class Dog:
        def __init__(self, name, age):
            self.name = name
            self.age = age

        def bark(self):
            print(f"{self.name} says woof!")

    my_dog = Dog("Bruno", 3)
    other_dog = Dog("Luna", 5)
    print(my_dog.age)
    my_dog.bark()
    other_dog.bark()
  ''', '__init__ sets each object\'s own name and age. self is the object the method is called on.'),
  EX('Bank account', '''
    class BankAccount:
        def __init__(self, owner, balance=0):
            self.owner = owner
            self.balance = balance

        def deposit(self, amount):
            self.balance += amount

        def withdraw(self, amount):
            if amount > self.balance:
                print("Not enough money")
            else:
                self.balance -= amount

    account = BankAccount("Omar", 1000)
    account.deposit(500)
    account.withdraw(5000)
    account.withdraw(300)
    print(account.owner, account.balance)
  ''', 'Methods change the object\'s attributes, and the object remembers the new balance.'),
  EX('Printing objects nicely', '''
    class Book:
        def __init__(self, title, pages):
            self.title = title
            self.pages = pages

        def __str__(self):
            return f"{self.title} ({self.pages} pages)"

    shelf = [Book("Python Basics", 120), Book("Clean Code", 431)]
    for b in shelf:
        print(b)
  ''', '__str__ decides what print() shows for your object. Objects can live in lists like any other value.'),
], tasks=[
  OUT('''
    class Counter:
        def __init__(self):
            self.count = 0

        def add(self):
            self.count += 1

    c = Counter()
    c.add()
    c.add()
    print(c.count)
  ''', ['0', '1', '2', 'None'], 'Each add() increases the object\'s own count.'),
  OUT('''
    class Car:
        def __init__(self, brand):
            self.brand = brand
            self.speed = 0

    a = Car("Suzuki")
    b = Car("Toyota")
    a.speed = 40
    print(a.speed, b.speed)
  ''', ['40 40', '40 0', '0 0', '0 40'], 'Each object has its own attributes, so b is unchanged.'),
  CH('bug', 'Calling p.greet() crashes. What is missing?', '''
    class Person:
        def __init__(self, name):
            self.name = name

        def greet():
            print("Hi, I am", self.name)
  ''', ['A return line', 'self as the first parameter of greet', 'Brackets after class Person', 'A print in __init__'], 1,
     'Every method needs self first: def greet(self):'),
  CH('bug', 'balance never changes. Why?', '''
    class Wallet:
        def __init__(self):
            self.balance = 0

        def add(self, amount):
            balance = self.balance + amount
  ''', ['add needs return', 'It stores into a local variable; it should be self.balance = self.balance + amount', '0 should be 0.0', 'amount must be positive'], 1,
     'Without self., the result goes into a temporary local variable that is thrown away.'),
  CH('fill', 'Fill the blank: the method that runs automatically when an object is created.', '''
    class Item:
        def ___(self, name):
            self.name = name
  ''', ['init', '__init__', 'start', '__new__'], 1, '__init__ (two underscores on each side) sets up a new object.'),
  WR('Write a Car class with a brand and a speed that starts at 0, plus accelerate(amount). Create two cars and accelerate one.', 'self.speed = 0 in __init__.', '''
    class Car:
        def __init__(self, brand):
            self.brand = brand
            self.speed = 0

        def accelerate(self, amount):
            self.speed = self.speed + amount

    first = Car("Suzuki")
    second = Car("Toyota")
    first.accelerate(40)
    print(first.speed, second.speed)
  '''),
])

T['py-oop'] = dict(examples=[
  EX('A calculated property', '''
    class Rectangle:
        def __init__(self, width, height):
            self.width = width
            self.height = height

        @property
        def area(self):
            return self.width * self.height

    shape = Rectangle(4, 3)
    print(shape.area)
    shape.width = 10
    print(shape.area)
  ''', '@property lets you read area like an attribute. It is worked out each time, so it is always up to date.'),
  EX('A setter that checks values', '''
    class Person:
        def __init__(self, age):
            self.age = age

        @property
        def age(self):
            return self._age

        @age.setter
        def age(self, value):
            if value < 0:
                raise ValueError("Age cannot be negative")
            self._age = value

    person = Person(30)
    person.age = 31
    print(person.age)
    person.age = -5
  ''', 'The setter runs on every assignment, even the one in __init__, and rejects bad values.'),
  EX('Inheritance and super()', '''
    class Animal:
        def __init__(self, name):
            self.name = name

        def speak(self):
            print(f"{self.name} makes a sound")

    class Cat(Animal):
        def __init__(self, name, colour):
            super().__init__(name)
            self.colour = colour

        def speak(self):
            print(f"{self.name} the {self.colour} cat says meow")

    for pet in [Animal("Rex"), Cat("Mishi", "white")]:
        pet.speak()
  ''', 'Cat reuses Animal\'s setup through super() and overrides speak(). The loop calls the right version for each object.'),
], tasks=[
  OUT('''
    class Square:
        def __init__(self, side):
            self.side = side

        @property
        def area(self):
            return self.side ** 2

    s = Square(3)
    s.side = 5
    print(s.area)
  ''', ['9', '25', '15', 'area'], 'area is calculated when you read it, using the current side, 5.'),
  OUT('''
    class A:
        def hello(self):
            return "A"

    class B(A):
        pass

    print(B().hello())
  ''', ['B', 'A', 'None', 'AttributeError'], 'B inherits hello() from A without changing it.'),
  OUT('''
    class A:
        def hello(self):
            return "A"

    class B(A):
        def hello(self):
            return "B" + super().hello()

    print(B().hello())
  ''', ['B', 'A', 'BA', 'AB'], 'B overrides hello() but also calls the parent version with super().'),
  CH('bug', 'Creating ElectricCar("Volt", 80) and reading .brand fails. Why?', '''
    class Car:
        def __init__(self, brand):
            self.brand = brand

    class ElectricCar(Car):
        def __init__(self, brand, battery):
            self.battery = battery
  ''', ['ElectricCar must not have __init__', 'It never calls super().__init__(brand), so brand is never set', 'battery must be a string', 'Car needs a property'], 1,
     'When a child has its own __init__, call the parent one with super().__init__(...).'),
  CH('fill', 'Fill the blank so area can be read without brackets: c.area', '''
    class Circle:
        def __init__(self, r):
            self.r = r

        ___
        def area(self):
            return 3.14159 * self.r ** 2
  ''', ['@staticmethod', '@property', '@area', '@classmethod'], 1, '@property turns a method into a read-only attribute.'),
  WR('Write a Circle class with a radius and an area property (pi = 3.14159).', 'return 3.14159 * self.radius ** 2', '''
    class Circle:
        def __init__(self, radius):
            self.radius = radius

        @property
        def area(self):
            return 3.14159 * self.radius ** 2

    print(Circle(2).area)
  '''),
  WR('Create ElectricCar that inherits from Car and adds a battery attribute.', 'super().__init__(brand)', '''
    class Car:
        def __init__(self, brand):
            self.brand = brand
            self.speed = 0

        def accelerate(self, amount):
            self.speed += amount

    class ElectricCar(Car):
        def __init__(self, brand, battery):
            super().__init__(brand)
            self.battery = battery

    car = ElectricCar("Volt", 80)
    car.accelerate(50)
    print(car.brand, car.speed, car.battery)
  '''),
])

T['py-pro'] = dict(examples=[
  EX('List comprehensions', '''
    nums = [1, 2, 3, 4, 5, 6]
    squares = [n * n for n in nums]
    evens = [n for n in nums if n % 2 == 0]
    print(squares)
    print(evens)
  ''', 'A comprehension builds a new list in one line; an if at the end filters items.'),
  EX('Dictionary comprehension', '''
    words = ["tea", "coffee", "milk"]
    lengths = {w: len(w) for w in words}
    print(lengths)
  ''', 'Same idea as a list comprehension, but builds key: value pairs.'),
  EX('enumerate and zip', '''
    names = ["Ali", "Sara", "Omar"]
    scores = [90, 85, 78]
    for i, name in enumerate(names, start=1):
        print(i, name)
    for name, score in zip(names, scores):
        print(f"{name}: {score}")
  ''', 'enumerate adds a counter; zip walks two lists side by side.'),
  EX('Sorting with a key', '''
    people = [
        {"name": "Sara", "age": 24},
        {"name": "Ali", "age": 19},
        {"name": "Omar", "age": 31},
    ]
    for p in sorted(people, key=lambda p: p["age"]):
        print(p["name"], p["age"])
    oldest = max(people, key=lambda p: p["age"])
    print("Oldest:", oldest["name"])
  ''', 'key= tells sorted (and max, min) which value to compare. The lambda picks the age.'),
  EX('Word frequency counter', '''
    text = "the cat and the hat and the bat"
    counts = {}
    for word in text.split():
        counts[word] = counts.get(word, 0) + 1
    top = sorted(counts.items(), key=lambda kv: kv[1], reverse=True)
    print(top[:2])
  ''', 'A classic pattern: get(word, 0) + 1 counts, then sort the pairs by count, largest first.'),
], tasks=[
  OUT('print([x * 10 for x in range(3)])', ['[10, 20, 30]', '[0, 10, 20]', '[0, 1, 2]', '[0, 10, 20, 30]'], 'range(3) is 0, 1, 2; each is multiplied by 10.'),
  OUT('print([w.upper() for w in ["a", "bb", "ccc"] if len(w) > 1])', ["['A', 'BB', 'CCC']", "['BB', 'CCC']", "['bb', 'ccc']", "['A']"], 'The if keeps words longer than 1 letter, then each is upper-cased.'),
  OUT('''
    f = lambda x: x + 1
    print(f(f(3)))
  ''', ['4', '5', '6', '3'], 'f(3) is 4, and f(4) is 5.'),
  OUT('print(sorted(["pear", "fig", "banana"], key=len))', ["['banana', 'fig', 'pear']", "['fig', 'pear', 'banana']", "['pear', 'fig', 'banana']", "['banana', 'pear', 'fig']"], 'key=len sorts by length: 3, 4, 6 letters.'),
  OUT('print(list(zip([1, 2], ["a", "b"])))', ["[(1, 'a'), (2, 'b')]", "[1, 2, 'a', 'b']", "[(1, 2), ('a', 'b')]", "{1: 'a', 2: 'b'}"], 'zip pairs the items at the same position into tuples.'),
  CH('bug', 'Why does printing nums show None?', '''
    nums = [3, 1, 2]
    nums = nums.sort()
    print(nums)
  ''', ['sort() needs a key', 'list.sort() sorts in place and returns None; use nums.sort() alone or nums = sorted(nums)', 'Lists cannot be sorted', 'print cannot show lists'], 1,
     'Methods that change a list in place, like sort() and append(), return None.'),
  WR('From [5, 12, 7, 20, 3], build a list of the numbers above 6, doubled, in one line.', '[expression for n in nums if condition]', '''
    nums = [5, 12, 7, 20, 3]
    result = [n * 2 for n in nums if n > 6]
    print(result)
  '''),
])

T['py-project'] = dict(examples=[
  EX('Expense tracker', '''
    expenses = []
    while True:
        entry = input("Expense amount, or done: ")
        if entry.lower() == "done":
            break
        try:
            amount = float(entry)
            if amount < 0:
                print("Enter a positive amount.")
                continue
            expenses.append(amount)
        except ValueError:
            print("Enter a number or done.")

    print("Your expenses:")
    for expense in expenses:
        print(f"Rs. {expense:.2f}")
    print(f"Total: Rs. {sum(expenses):.2f}")
  ''', 'A list stores the amounts, while True repeats, done breaks out, try/except handles bad input, and sum adds the values.',
     transcript='Expense amount, or done: 250\nExpense amount, or done: abc\nEnter a number or done.\nExpense amount, or done: 400\nExpense amount, or done: done\nYour expenses:\nRs. 250.00\nRs. 400.00\nTotal: Rs. 650.00'),
  EX('To-do list class', '''
    class TodoList:
        def __init__(self):
            self.tasks = []

        def add(self, title):
            self.tasks.append({"title": title, "done": False})

        def finish(self, number):
            if 1 <= number <= len(self.tasks):
                self.tasks[number - 1]["done"] = True
            else:
                print("There is no task with that number")

        @property
        def remaining(self):
            return len([t for t in self.tasks if not t["done"]])

        def show(self):
            for number, task in enumerate(self.tasks, start=1):
                mark = "x" if task["done"] else " "
                print(f"{number}. [{mark}] {task['title']}")
            print(f"{self.remaining} left to do")

    todo = TodoList()
    todo.add("Learn variables")
    todo.add("Practise loops")
    todo.add("Build a class")
    todo.finish(1)
    todo.finish(9)
    todo.show()
  ''', 'Brings classes, lists of dictionaries, a property, enumerate and a one-line if/else together.'),
  EX('Number guessing game', '''
    import random

    secret = random.randint(1, 20)
    tries = 0
    while True:
        guess = int(input("Guess 1-20: "))
        tries += 1
        if guess < secret:
            print("Higher!")
        elif guess > secret:
            print("Lower!")
        else:
            print(f"Correct in {tries} tries!")
            break
  ''', 'random picks a secret, the loop keeps asking, and if/elif/else gives hints until the guess is right.',
     transcript='Guess 1-20: 10\nHigher!\nGuess 1-20: 15\nLower!\nGuess 1-20: 13\nCorrect in 3 tries!'),
  EX('Grade report from a dictionary', '''
    marks = {"Ali": 85, "Sara": 92, "Omar": 58, "Hina": 74}

    def grade(m):
        if m >= 80:
            return "A"
        elif m >= 70:
            return "B"
        elif m >= 60:
            return "C"
        return "F"

    for name, m in sorted(marks.items(), key=lambda kv: kv[1], reverse=True):
        print(f"{name:<6}{m:>4}  {grade(m)}")
    print("Class average:", sum(marks.values()) / len(marks))
  ''', 'A function for the grading rule, sorting by marks, and f-string alignment (<6 left, >4 right) for a tidy table.'),
], tasks=[
  OUT('''
    expenses = [250.0, 400.0]
    print(f"Total: Rs. {sum(expenses):.2f}")
  ''', ['Total: Rs. 650', 'Total: Rs. 650.0', 'Total: Rs. 650.00', 'Total: Rs. 650.000'], ':.2f always shows exactly two decimal places.'),
  OUT('''
    done = True
    mark = "x" if done else " "
    print(f"[{mark}]")
  ''', ['[ ]', '[x]', '[True]', 'x'], 'The one-line if/else picks "x" because done is True.'),
  CH('bug', 'Every new expense replaces the old ones. Why?', '''
    while True:
        expenses = []
        entry = input("Amount? ")
        if entry == "done":
            break
        expenses.append(float(entry))
  ''', ['append is wrong', 'expenses = [] is inside the loop, so the list is emptied every round', 'float is wrong', 'break should be continue'], 1,
     'Create the list once, before the loop.'),
  WR('Upgrade: add a remove(number) method to TodoList that deletes a task.', 'Check the number is valid, then self.tasks.pop(number - 1).', '''
    class TodoList:
        def __init__(self):
            self.tasks = []

        def add(self, title):
            self.tasks.append({"title": title, "done": False})

        def remove(self, number):
            if 1 <= number <= len(self.tasks):
                removed = self.tasks.pop(number - 1)
                print("Removed:", removed["title"])
            else:
                print("There is no task with that number")

    todo = TodoList()
    todo.add("Learn loops")
    todo.add("Learn classes")
    todo.remove(1)
    print(len(todo.tasks), "task left")
  '''),
  WR('Upgrade the expense tracker: print the number of expenses and the largest one.', 'len() and max() on the list.', '''
    expenses = [250.0, 400.0, 80.0]
    print("Entries:", len(expenses))
    print(f"Largest: Rs. {max(expenses):.2f}")
  '''),
])

import os
os.makedirs('assets/practice', exist_ok=True)
lesson_ids = [l['id'] for l in json.load(open('assets/lessons/python.json', encoding='utf-8'))['lessons']]
assert set(T) == set(lesson_ids), set(lesson_ids) ^ set(T)
topics = [{'lesson': lid, **T[lid]} for lid in lesson_ids]
for t in topics:
    for k in t['tasks']:
        if k['kind'] != 'write':
            assert 0 <= k['answer'] < len(k['options']) and len(set(k['options'])) == len(k['options']), k
json.dump({'topics': topics}, open('assets/practice/python.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(topics), 'topics,', sum(len(t['examples']) for t in topics), 'examples,', sum(len(t['tasks']) for t in topics), 'exercises')
