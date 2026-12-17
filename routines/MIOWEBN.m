MIOWEBN ; Beginner curriculum - trusted fixed routes, no code execution
 QUIT
REG(CONF)
 DO GET^MIO("/learn","INDEX^MIOWEBN")
 DO GET^MIO("/learn/lesson/:id","LESSON^MIOWEBN")
 QUIT
INDEX(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"learn","Learn MUMPS as your first programming language","Start learning M with 50 beginner lessons, guided code traces, terminal examples and practical exercises.")
 QUIT
LESSON(DEV,CONF,REQ,CTX)
 NEW ID,TITLE
 SET ID=$$PARAM^MIO(.REQ,"id","")
 SET TITLE=$$TITLE(ID)
 IF TITLE="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Lesson not found",404) QUIT
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"learn-"_ID,TITLE_" - Learn MUMPS","Beginner MUMPS programming lesson "_ID)
 QUIT
TITLE(ID)
 IF ID'?2N QUIT ""
 IF ID="01" QUIT "Your first instruction"
 IF ID="02" QUIT "Values and quotation marks"
 IF ID="03" QUIT "Remember a value"
 IF ID="04" QUIT "Change information"
 IF ID="05" QUIT "Calculate with expressions"
 IF ID="06" QUIT "Receive information"
 IF ID="07" QUIT "Ask a question"
 IF ID="08" QUIT "Make a decision"
 IF ID="09" QUIT "Repeat an instruction"
 IF ID="10" QUIT "Your first saved routine"
 IF ID="11" QUIT "Give information an address"
 IF ID="12" QUIT "Build a tree of information"
 IF ID="13" QUIT "Leave room for missing information"
 IF ID="14" QUIT "Remove a branch"
 IF ID="15" QUIT "Inspect a node"
 IF ID="16" QUIT "Read an optional value"
 IF ID="17" QUIT "Visit keys in order"
 IF ID="18" QUIT "Two kinds of memory"
 IF ID="19" QUIT "Remember between processes"
 IF ID="20" QUIT "Build a contact directory"
 IF ID="21" QUIT "Call a named block"
 IF ID="22" QUIT "See the call stack"
 IF ID="23" QUIT "Share a local variable"
 IF ID="24" QUIT "Protect a caller's value"
 IF ID="25" QUIT "Give a routine an argument"
 IF ID="26" QUIT "Let a routine update a variable"
 IF ID="27" QUIT "Return an answer"
 IF ID="28" QUIT "Compose small functions"
 IF ID="29" QUIT "Find and repair a mistake"
 IF ID="30" QUIT "Build a reusable calculator"
 IF ID="31" QUIT "Count the characters"
 IF ID="32" QUIT "Select characters by position"
 IF ID="33" QUIT "Locate a word"
 IF ID="34" QUIT "Separate a record into fields"
 IF ID="35" QUIT "Count and visit fields"
 IF ID="36" QUIT "Update part of a record"
 IF ID="37" QUIT "Transform characters"
 IF ID="38" QUIT "Choose a value"
 IF ID="39" QUIT "Recognize a format"
 IF ID="40" QUIT "Build a record formatter"
 IF ID="41" QUIT "Design a record"
 IF ID="42" QUIT "Create a record safely"
 IF ID="43" QUIT "Retrieve a record"
 IF ID="44" QUIT "Update and delete deliberately"
 IF ID="45" QUIT "Validate before writing"
 IF ID="46" QUIT "Separate responsibilities"
 IF ID="47" QUIT "Coordinate competing processes"
 IF ID="48" QUIT "Commit related changes together"
 IF ID="49" QUIT "Test a contract"
 IF ID="50" QUIT "Build a persistent journal"
 QUIT ""
