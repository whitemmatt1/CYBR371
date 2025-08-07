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

# Create groups for better access control
echo "Creating groups..."
groupadd ${COURSE_CODE}_lecturers
groupadd ${COURSE_CODE}_tutors
groupadd ${COURSE_CODE}_students

echo "Creating student users and adding them to group..."
# Create student users and add them to student group
for i in $(seq -w 1 $NUM_STUDENTS); do
    STUDENT="student$i"
    useradd --no-create-home --no-user-group "$STUDENT"
    usermod -a -G ${COURSE_CODE}_students "$STUDENT"
done

echo "Creating lecturer users and adding them to group..."
# Create lecturer users and add them to lecturer group
for lecturer in "${LECTURERS[@]}"; do
    useradd --no-create-home --no-user-group "$lecturer"
    usermod -a -G ${COURSE_CODE}_lecturers "$lecturer"
done

echo "Creating tutor users and adding them to group..."
# Create tutor users and add them to tutor group
for tutor in "${TUTORS[@]}"; do
    useradd --no-create-home --no-user-group "$tutor"
    usermod -a -G ${COURSE_CODE}_tutors "$tutor"
done

# Set base permissions for the course directory
echo "Setting base directory permissions..."
chmod 750 "$COURSE_DIR"
chown root:${COURSE_CODE}_lecturers "$COURSE_DIR"
setfacl -m g:${COURSE_CODE}_tutors:rx "$COURSE_DIR"
setfacl -m g:${COURSE_CODE}_students:rx "$COURSE_DIR"

# Create the grades file and set permissions
echo "Setting up grades file..."
touch "$COURSE_DIR/grades/grades.xlsx"
chmod 770 "$COURSE_DIR/grades"
chmod 660 "$COURSE_DIR/grades/grades.xlsx"
chown -R root:${COURSE_CODE}_lecturers "$COURSE_DIR/grades"
setfacl -m g:${COURSE_CODE}_tutors:rwx "$COURSE_DIR/grades"
setfacl -m g:${COURSE_CODE}_tutors:rw "$COURSE_DIR/grades/grades.xlsx"

# Create assessment directories and files with proper permissions
echo "Setting up assessment directories and files..."
chmod 750 "$COURSE_DIR/assessments"
chown root:${COURSE_CODE}_lecturers "$COURSE_DIR/assessments"
setfacl -m g:${COURSE_CODE}_tutors:rx "$COURSE_DIR/assessments"
setfacl -m g:${COURSE_CODE}_students:rx "$COURSE_DIR/assessments"

for assess in "${ASSESSMENTS[@]}"; do
    ASSESSMENT_DIR="$COURSE_DIR/assessments/$assess"
    mkdir -p "$ASSESSMENT_DIR"
    
    # Create assessment files
    touch "$ASSESSMENT_DIR/questions.pdf"
    touch "$ASSESSMENT_DIR/solutions.pdf"
    
    # Set directory permissions
    chmod 750 "$ASSESSMENT_DIR"
    chown root:${COURSE_CODE}_lecturers "$ASSESSMENT_DIR"
    setfacl -m g:${COURSE_CODE}_tutors:rx "$ASSESSMENT_DIR"
    setfacl -m g:${COURSE_CODE}_students:rx "$ASSESSMENT_DIR"
    
    # Set file permissions for questions.pdf (everyone can read)
    chmod 640 "$ASSESSMENT_DIR/questions.pdf"
    chown root:${COURSE_CODE}_lecturers "$ASSESSMENT_DIR/questions.pdf"
    setfacl -m g:${COURSE_CODE}_tutors:r "$ASSESSMENT_DIR/questions.pdf"
    setfacl -m g:${COURSE_CODE}_students:r "$ASSESSMENT_DIR/questions.pdf"
    
    # Set file permissions for solutions.pdf (only lecturers and tutors can read)
    chmod 640 "$ASSESSMENT_DIR/solutions.pdf"
    chown root:${COURSE_CODE}_lecturers "$ASSESSMENT_DIR/solutions.pdf"
    setfacl -m g:${COURSE_CODE}_tutors:r "$ASSESSMENT_DIR/solutions.pdf"
    # No access for students to solutions
done

# Setup for student submissions
echo "Setting up student submission directories..."
chmod 750 "$COURSE_DIR/submissions"
chown root:${COURSE_CODE}_lecturers "$COURSE_DIR/submissions"
setfacl -m g:${COURSE_CODE}_tutors:rx "$COURSE_DIR/submissions"
setfacl -m g:${COURSE_CODE}_students:rx "$COURSE_DIR/submissions"

# Create student submission directories with proper permissions
for i in $(seq -w 1 $NUM_STUDENTS); do
    STUDENT="student$i"
    STUDENT_SUBMISSION_DIR="$COURSE_DIR/submissions/$STUDENT"
    mkdir -p "$STUDENT_SUBMISSION_DIR"
    
    # Set student submission directory permissions
    # Only the student owner can access their directory
    chmod 750 "$STUDENT_SUBMISSION_DIR"
    chown root:${COURSE_CODE}_lecturers "$STUDENT_SUBMISSION_DIR"
    setfacl -m u:$STUDENT:rx "$STUDENT_SUBMISSION_DIR"
    setfacl -m g:${COURSE_CODE}_tutors:rx "$STUDENT_SUBMISSION_DIR"
    
    for assess in "${ASSESSMENTS[@]}"; do
        ASSESSMENT_SUBMISSION_DIR="$STUDENT_SUBMISSION_DIR/$assess"
        mkdir -p "$ASSESSMENT_SUBMISSION_DIR"
        
        # Set permissions for assessment submission directory
        chmod 750 "$ASSESSMENT_SUBMISSION_DIR"
        chown root:${COURSE_CODE}_lecturers "$ASSESSMENT_SUBMISSION_DIR"
        setfacl -m u:$STUDENT:rx "$ASSESSMENT_SUBMISSION_DIR"
        setfacl -m g:${COURSE_CODE}_tutors:rx "$ASSESSMENT_SUBMISSION_DIR"
        
        # Create and set permissions for answers.docx
        # Student can modify but not delete, lecturers and tutors can read
        touch "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
        chmod 640 "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
        chown root:${COURSE_CODE}_lecturers "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
        setfacl -m u:$STUDENT:rw "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
        setfacl -m g:${COURSE_CODE}_tutors:r "$ASSESSMENT_SUBMISSION_DIR/answers.docx"
        # Remove delete permission from student on the file by making parent directory sticky
        chmod +t "$ASSESSMENT_SUBMISSION_DIR"
    done
done

echo "Access control setup completed successfully!"
