#!/bin/bash


export JAVA_HOME="$HOME/.sdkman/candidates/java/current"
export PATH="$JAVA_HOME/bin:$HOME/.sdkman/candidates/kotlin/current/bin:$PATH"
JAVA_BIN="$JAVA_HOME/bin"

FILE_NAME=$FILE_PATH
FILE_EXTENSION=${FILE_NAME##*.}

TOTAL_TIME=0

FIRST_COLUMN_WIDTH=100
SECOND_COLUMN_WIDTH=50
DEFAULT_WIDTH=20

print_first_column() {
	echo -n "|"
	data="$1"
	width="$FIRST_COLUMN_WIDTH"
	len=${#data}
	extra_space=$((width - len - 1))
	echo -n " "
	echo -n "$data"
	for ((i = 0; i < extra_space; i++)); do
	    echo -n " "
	done
	echo -n "|"
}

print_second_column() {
	data="$1"
	width="$SECOND_COLUMN_WIDTH"
	len=${#data}
	extra_space=$((width - len - 1))
	for ((i = 0; i < extra_space; i++)); do
	    echo -n " "
	done
	echo -n "$data"
	echo -n " "
	echo "|"
}

print_table_row() {
	data1="$1"
	data2="$2"
	print_first_column "$data1"
	print_second_column "$data2"
}

print_table_separator() {
	echo -n "+"
	for ((i = 0; i < $FIRST_COLUMN_WIDTH; i++)); do
	    echo -n "-"
	done
	echo -n "+"
	for ((i = 0; i < $SECOND_COLUMN_WIDTH; i++)); do
	    echo -n "-"
	done
	echo "+"
}

print_table_separator
print_table_row "📄️ $FILE_PATH" ""
print_table_row "📥️ $INPUT_FILE_PATH" ""
print_table_row "📤️ $OUTPUT_FILE_PATH" ""
print_table_separator
echo 
	
format_time () {
	time_in_millis=$1
	milliseconds=$((time_in_millis % 1000))
	seconds=$((time_in_millis / 1000))
	minutes=$((seconds / 60))
	seconds=$((seconds % 60))
	hours=$((minutes / 60))
	minutes=$((minutes % 60))
	pretty_time=""
	if [ $hours -gt 0 ]; then
		padded_hours=$(printf "%2d" "$hours")
		pretty_time="$pretty_time  ${padded_hours} hrs"
	else
		pretty_time="$pretty_time        "
	fi
	if [ $minutes -gt 0 ]; then
		padded_minutes=$(printf "%2d" $minutes)
		pretty_time="$pretty_time  ${padded_minutes} min"
	else
		pretty_time="$pretty_time        "
	fi
	if [ $seconds -gt 0 ]; then
		padded_seconds=$(printf "%2d" $seconds)
		pretty_time="$pretty_time  ${padded_seconds} s"
	else
		pretty_time="$pretty_time      "
	fi
	if [ $milliseconds -gt 0 ]; then
		padded_milliseconds=$(printf "%3d" $milliseconds)
		pretty_time="$pretty_time  $padded_milliseconds ms"
	else
		pretty_time="$pretty_time        "
	fi
	echo "$pretty_time"
}

setup_node() {
	print_table_separator
	print_first_column "⚙️ Set up "
	start=`date +%s%3N`
	#This is required because it is not loaded by default when another terminal is opened.
	#In the normal terminal, this is loaded from ~/.bashrc
	NVM_DIR="$HOME/.nvm"
	[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
	[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
	end=`date +%s%3N`
	timeTaken=`expr $end - $start`
	TOTAL_TIME=`expr $TOTAL_TIME + $timeTaken`

	print_second_column "$(format_time $timeTaken)"
}

setup_node

format_document () {
	start=`date +%s%3N`
	format_output=$(eval $FORMAT_CMD 2>&1)
	format_response_code=$?
	end=`date +%s%3N`
	timeTaken=`expr $end - $start`
	TOTAL_TIME=`expr $TOTAL_TIME + $timeTaken`
	[ $format_response_code -eq 0 ] && print_table_row "💫️ Code formatting successful  ($format_output)" "$(format_time $timeTaken)" || print_table_row "🤖️ Could not format code. ERROR CODE: $format_response_code" "$(format_time $timeTaken)"
}

compile_and_run () {
	print_table_row "$BEFORE_COMPILE_MSG"
	start=`date +%s%3N`
	$COMPILATION_CMD
	compilation_response_code=$?
	end=`date +%s%3N`
	timeTaken=`expr $end - $start`
	TOTAL_TIME=`expr $TOTAL_TIME + $timeTaken`
	[ $compilation_response_code -eq 0 ] && ( 
		print_table_row "$AFTER_COMPILE_MSG" "$(format_time $timeTaken)"
		run
	) ||
		print_table_row "$COMPILATION_ERR_MSG" "$(format_time $timeTaken)"
}



run() {
	print_first_column "$BEFORE_EXECUTION_MSG"
	start=`date +%s%3N`
	if [[ -n "${INPUT_FILE_PATH}" && -n "${OUTPUT_FILE_PATH}" && -f "${INPUT_FILE_PATH}" && -f "${OUTPUT_FILE_PATH}" && -n "${EXECUTION_CMD_WITH_INOUT_FILES}" ]]; then
	    eval "$EXECUTION_CMD_WITH_INOUT_FILES"
	else
	    gnome-terminal --title="$FILE_PATH" -- bash -c "$EXECUTION_CMD"
	fi
	#sleep 0.1
	#wmctrl -a "$FILE_PATH" -b add,above
	end=`date +%s%3N`
	timeTaken=`expr $end - $start`
	TOTAL_TIME=`expr $TOTAL_TIME + $timeTaken`
	print_second_column  "$(format_time $timeTaken)"
	display_total_time
}


display_total_time() {
	print_table_separator
	print_table_row "🕑️ Total Time" "$(format_time $TOTAL_TIME)"
	print_table_separator
}

case "$FILE_EXTENSION" in
	"java")
		LANGUAGE_PRETTY_NAME="Java"
		EXECUTABLE_FILE=$(basename "$FILE_PATH" .java)
		FORMAT_CMD="npx prettier $FILE_PATH --write --plugin=prettier-plugin-java --print-width=200 --tab-width=4 --use-tabs=true"
		COMPILATION_CMD="$JAVA_BIN/javac $FILE_PATH"
		EXECUTION_CMD="
			"$JAVA_BIN/java" $EXECUTABLE_FILE
			rm "$EXECUTABLE_FILE.class"
			rm -f "$EXECUTABLE_FILE*.class"
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			"$JAVA_BIN/java" $EXECUTABLE_FILE  < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
			rm "$EXECUTABLE_FILE.class"
			rm -f "$EXECUTABLE_FILE*.class"
		"
		BEFORE_COMPILE_MSG="▶️ Compiling $LANGUAGE_PRETTY_NAME file"
		BEFORE_EXECUTION_MSG="✅️ Running..."
		AFTER_COMPILE_MSG="🆗️ Compilation successful"
		COMPILATION_ERR_MSG="🔴️ Compilation error"
		format_document
		compile_and_run
		;;
	"cpp")
		LANGUAGE_PRETTY_NAME="C++"
		EXECUTABLE_FILE=$(basename "$FILE_PATH" .cpp)
		FORMAT_CMD="clang-format -i --style='{ColumnLimit: 200, IndentWidth: 4, TabWidth: 4, UseTab: Always}' \"$FILE_PATH\""
		COMPILATION_CMD="g++ $FILE_PATH -o $EXECUTABLE_FILE"
		EXECUTION_CMD="
			./$EXECUTABLE_FILE
			rm $EXECUTABLE_FILE
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			./$EXECUTABLE_FILE  < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
			rm $EXECUTABLE_FILE
		"
		BEFORE_COMPILE_MSG="▶️ Compiling $LANGUAGE_PRETTY_NAME file"
		BEFORE_EXECUTION_MSG="✅️ Running..."
		AFTER_COMPILE_MSG="🆗️ Compilation successful"
		COMPILATION_ERR_MSG="🔴️ Compilation error"
		format_document
		compile_and_run
		;;
	"kt")
		LANGUAGE_PRETTY_NAME="Kotlin"
		EXECUTABLE_FILE=$(basename "$FILE_PATH" .kt)
		FORMAT_CMD="JAVA_TOOL_OPTIONS=\"--sun-misc-unsafe-memory-access=allow\"npx prettier $FILE_PATH --write --plugin=prettier-plugin-kotlin --print-width=200 --tab-width=4 --use-tabs=true"
		COMPILATION_CMD="kotlinc $FILE_PATH -include-runtime -d "$EXECUTABLE_FILE.jar""
		EXECUTION_CMD="
			"$JAVA_BIN/java" -jar "$EXECUTABLE_FILE.jar"
			rm "$EXECUTABLE_FILE.jar"
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			"$JAVA_BIN/java" -jar "$EXECUTABLE_FILE.jar"  < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
			rm "$EXECUTABLE_FILE.jar"
		"
		BEFORE_COMPILE_MSG="▶️ Compiling $LANGUAGE_PRETTY_NAME file"
		BEFORE_EXECUTION_MSG="✅️ Running..."
		AFTER_COMPILE_MSG="🆗️ Compilation successful"
		COMPILATION_ERR_MSG="🔴️ Compilation error"
#		format_document
		compile_and_run
		;;
	"cs")
		LANGUAGE_PRETTY_NAME="C#"
		EXECUTABLE_FILE=$(basename "$FILE_PATH" .cs)
		FORMAT_CMD=""
		COMPILATION_CMD="mono-csc $FILE_PATH"
		EXECUTION_CMD="
			mono "$EXECUTABLE_FILE.exe"
			rm "$EXECUTABLE_FILE.exe"
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			mono "$EXECUTABLE_FILE.exe" < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
			rm "$EXECUTABLE_FILE.exe"
		"
		BEFORE_COMPILE_MSG="▶️ Compiling $LANGUAGE_PRETTY_NAME file"
		BEFORE_EXECUTION_MSG="✅️ Running..."
		AFTER_COMPILE_MSG="🆗️ Compilation successful"
		COMPILATION_ERR_MSG="🔴️ Compilation error"
#		format_document
		compile_and_run
		;;
	"py")
		LANGUAGE_PRETTY_NAME="Python"
		FORMAT_CMD=""
		EXECUTION_CMD="
			python3 $FILE_PATH
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			python3 $FILE_PATH < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
			$SHELL
		"
		BEFORE_EXECUTION_MSG="▶️ Executing $LANGUAGE_PRETTY_NAME file"
#		format_document
		run
		;;
	"js")
		LANGUAGE_PRETTY_NAME="JavaScript"
		FORMAT_CMD=""
		EXECUTION_CMD="
			echo \"Using nvm\"
			echo -n \"Default node version: \"
			node -v
			echo -e \"\e[1;47;30mPress Ctrl+D to finish the input\e[1;m\"
			node $FILE_PATH
			$SHELL
		"
		EXECUTION_CMD_WITH_INOUT_FILES="
			echo -n \" (nvm: default node: $(node -v))\"
			node $FILE_PATH < "$INPUT_FILE_PATH" > "$OUTPUT_FILE_PATH"
		"
		BEFORE_EXECUTION_MSG="▶️ Executing $LANGUAGE_PRETTY_NAME file"
#		format_document
		run
		;;
	*)
		echo "❕️ No support found for $FILE_EXTENSION file extension"
		exit 1
		;;
esac

