#!/bin/bash

# Check if the script is run as root
if [[ $EUID -ne 0 ]]; then
    echo "Error: This script must be run as root (or with sudo privileges)." >&2
    exit 1
fi

# Variables
COURSE_CODE="cybr371"
NUM_STUDENTS=112
ASSESSMENTS=("lab1" "lab2" "lab3" "lab4" "lab5" "assignment1" "assignment2" "midterm" "final") 
TUTORS=("alix" "annie" "david" "dedy" "krishna" "alvien")
LECTURERS=("arman" "lisa")

# Base course directory
COURSE_DIR="/courses/$COURSE_CODE"

echo "Creating directory structure..."

# Create main directories
mkdir -p "$COURSE_DIR/grades"
mkdir -p "$COURSE_DIR/assessments"
mkdir -p "$COURSE_DIR/submissions"

# Create the grades file
touch "$COURSE_DIR/grades/grades.xlsx"

# Create assessment directories and files
for assess in "${ASSESSMENTS[@]}"; do
    ASSESSMENT_DIR="$COURSE_DIR/assessments/$assess"
    mkdir -p "$ASSESSMENT_DIR"
    touch "$ASSESSMENT_DIR/questions.pdf"
    touch "$ASSESSMENT_DIR/solutions.pdf"
done

# Create student submission directories
for i in $(seq -w 1 $NUM_STUDENTS); do
    STUDENT="student$i"
    STUDENT_SUBMISSION_DIR="$COURSE_DIR/submissions/$STUDENT"
    mkdir -p "$STUDENT_SUBMISSION_DIR"

    for assess in "${ASSESSMENTS[@]}"; do
        ASSESSMENT_SUBMISSION_DIR="$STUDENT_SUBMISSION_DIR/$assess"
        mkdir -p "$ASSESSMENT_SUBMISSION_DIR"
        touch "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
    done
done

echo "Creating student users..."

# Create users (without home directories)
for i in $(seq -w 1 $NUM_STUDENTS); do
    STUDENT="student$i"
    useradd --no-create-home --no-user-group "$STUDENT"
done

echo "Creating lecturer users..."

for lecturer in "${LECTURERS[@]}"; do
    useradd --no-create-home --no-user-group "$lecturer"
done

echo "Creating tutor users..."

for tutor in "${TUTORS[@]}"; do
    useradd --no-create-home --no-user-group "$tutor"
done

echo "Initial directory structure (for layout 2) and users created."

echo "Making groups and adding users to groups"

# adds users to their respective groups
for lecturer in "${LECTURERS[@]}"; do 
	usermod -aG lecturers "$lecturer"
done

for tutor in "${TUTORS[@]}"; do
	usermod -aG tutors "$tutor"
done

for i in $(seq -w 1 $NUM_STUDENTS); do
	STUDENT="student$i"
	usermod -aG students "$STUDENT"
done

echo "setting permissions"

# cybr371/ dir access controls
# owner:rwx group:rwx others:r-x
chmod 775 "$COURSE_DIR"
chown root:lecturers "$COURSE_DIR"

# grades access controls
# Dir owner:rwx group:rwx others:---
# File owner:rw group:rw others:---
# group tutors given rx on dir and rw on file
chmod 770 "$COURSE_DIR/grades"
chmod 660 "$COURSE_DIR/grades/grades.xlsx"

chown root:lecturers "$COURSE_DIR/grades"
chown root:lecturers "$COURSE_DIR/grades/grades.xlsx"

setfacl -m g:tutors:rx "$COURSE_DIR/grades"
setfacl -m g:tutors:rw "$COURSE_DIR/grades/grades.xlsx"

# assessments 
# dirs owner:rwx groups:r-x others:---
# files owner:rw- groups:r-- others:---
# given groups students and tutors access to dirs 
# idk why -R dosent work so given lecturers rw to solutions and questions
for assess in "${ASSESSMENTS[@]}"; do
	A_DIR="$COURSE_DIR/assessments/$assess"
	chown -R root:lecturers "$A_DIR"
	chmod 750 "$A_DIR"
	setfacl -m g:students:rx "$A_DIR"
	setfacl -m g:tutors:rx "$A_DIR"
	
	chmod 640 "$A_DIR/solutions.pdf"
	chmod 644 "$A_DIR/questions.pdf"
	setfacl -m g:tutors:r "$A_DIR/solutions.pdf"
	setfacl -m g:lecturers:rw "$A_DIR/solutions.pdf"
	setfacl -m g:lecturers:rw "$A_DIR/questions.pdf"
done

# submissions 
# every student has rwx on their folder
# tutors have r perms
# so do lecturers
for i in $(seq -w 1 $NUM_STUDENTS); do
	STUDENT="student$i"
	S_DIR="$COURSE_DIR/submissions/$STUDENT"
	chown "$STUDENT:tutors" "$S_DIR"
	chmod 754 "$S_DIR"
	setfacl -m g:lecturers:rx "$S_DIR"
	for assess in "${ASSESSMENTS[@]}"; do
		A_SUB="$S_DIR/$assess"
		FILE="$A_SUB/answers.docx"
		chown "$STUDENT:tutors" "$FILE"
		chmod 744 "$FILE"
		setfacl -m g:lecturers:r "$FILE"
	done
done

echo "Permissions set"
