#!/bin/bash

# Gum utility functions library
# This library provides common gum-powered functions for container scripts

# Colors and styling
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly MAGENTA='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly WHITE='\033[0;37m'
readonly NC='\033[0m' # No Color

# Gum styling constants
readonly BORDER_DOUBLE='double'
readonly BORDER_NORMAL='normal'
readonly BORDER_ROUNDED='rounded'
readonly ALIGN_CENTER='center'
readonly ALIGN_LEFT='left'
readonly ALIGN_RIGHT='right'

# Function to display styled header
# Usage: show_header "Title" [width] [border_type] [alignment]
show_header() {
    local title="$1"
    local width="${2:-80}"
    local border_type="${3:-$BORDER_DOUBLE}"
    local alignment="${4:-$ALIGN_CENTER}"
    
    gum style \
        --border "$border_type" \
        --border-foreground 212 \
        --align "$alignment" \
        --width "$width" \
        --margin "1 2" \
        "$title"
}

# Function to display error message
# Usage: show_error "Error message"
show_error() {
    gum style --foreground 1 "❌ $1"
}

# Function to display success message
# Usage: show_success "Success message"
show_success() {
    gum style --foreground 2 "✅ $1"
}

# Function to display info message
# Usage: show_info "Info message"
show_info() {
    gum style --foreground 12 "ℹ️  $1"
}

# Function to display warning message
# Usage: show_warning "Warning message"
show_warning() {
    gum style --foreground 3 "⚠️  $1"
}

# Function to display debug message
# Usage: show_debug "Debug message"
show_debug() {
    if [ "${DEBUG:-false}" = "true" ]; then
        gum style --foreground 8 "🔍 $1"
    fi
}

# Function to show loading spinner
# Usage: show_spinner "Loading message" -- command_to_run
show_spinner() {
    local message="$1"
    shift
    
    gum spin --spinner dot --title "$message" -- "$@"
}

# Function to show confirmation dialog
# Usage: if confirm "Are you sure?"; then ...; fi
confirm() {
    local message="$1"
    local default="${2:-true}"
    
    gum confirm "$message" --default="$default"
}

# Function to get user input
# Usage: name=$(get_input "Enter your name" "John")
get_input() {
    local placeholder="$1"
    local default="$2"
    local value="$3"
    
    gum input --placeholder "$placeholder" --value "${value:-$default}"
}

# Function to get password input
# Usage: password=$(get_password "Enter password")
get_password() {
    local placeholder="$1"
    
    gum input --password --placeholder "$placeholder"
}

# Function to create a selection menu
# Usage: choice=$(choose_option "Option 1" "Option 2" "Option 3")
choose_option() {
    gum choose "$@"
}

# Function to create a filter menu
# Usage: selection=$(filter_options "Item 1" "Item 2" "Item 3")
filter_options() {
    gum filter "$@"
}

# Function to create a table display
# Usage: table_data | display_table [headers] [width]
display_table() {
    local headers="$1"
    local width="$2"
    
    if [ -n "$headers" ]; then
        gum table --header "$headers" --width "${width:-80}"
    else
        gum table --width "${width:-80}"
    fi
}

# Function to display content in pager
# Usage: echo "Content" | display_pager
display_pager() {
    gum pager
}

# Function to format text with markdown
# Usage: echo "# Title" | format_markdown
format_markdown() {
    gum format
}

# Function to join text elements
# Usage: join_text "Item 1" "Item 2" "Item 3"
join_text() {
    gum join "$@"
}

# Function to create a styled button
# Usage: button=$(create_button "Click Me")
create_button() {
    local text="$1"
    local foreground="${2:-212}"
    
    gum style --foreground "$foreground" --bold "$text"
}

# Function to create a progress bar
# Usage: show_progress 50 "Progress"
show_progress() {
    local percentage="$1"
    local message="$2"
    
    gum spin --spinner meter --title "$message" -- sleep 0.1
}

# Function to display a separator
# Usage: show_separator
show_separator() {
    echo ""
    gum style --foreground 8 "$(printf '─%.0s' {1..80})"
    echo ""
}

# Function to create a countdown
# Usage: countdown 3 "Starting"
countdown() {
    local seconds="$1"
    local message="$2"
    
    for i in $(seq "$seconds" -1 1); do
        gum style --foreground 3 "$message in $i..."
        sleep 1
    done
}

# Function to show a notification
# Usage: show_notification "Notification message"
show_notification() {
    local message="$1"
    local type="${2:-info}"  # info, success, warning, error
    
    case "$type" in
        "success")
            show_success "$message"
            ;;
        "warning")
            show_warning "$message"
            ;;
        "error")
            show_error "$message"
            ;;
        *)
            show_info "$message"
            ;;
    esac
}

# Function to create a loading animation
# Usage: show_loading "Loading..." 5
show_loading() {
    local message="$1"
    local duration="${2:-3}"
    
    gum spin --spinner minidot --title "$message" -- sleep "$duration"
}

# Function to display a checklist
# Usage: checklist=("Item 1" "Item 2" "Item 3")
#        show_checklist "${checklist[@]}"
show_checklist() {
    local items=("$@")
    
    for item in "${items[@]}"; do
        gum style --foreground 2 "✓ $item"
    done
}

# Function to display a checklist with selection
# Usage: selected_items=$(checklist_select "Item 1" "Item 2" "Item 3")
checklist_select() {
    gum choose --no-limit "$@"
}

# Function to create a styled box
# Usage: show_box "Content" [title]
show_box() {
    local content="$1"
    local title="$2"
    
    if [ -n "$title" ]; then
        gum style \
            --border double \
            --border-foreground 212 \
            --width 80 \
            --align center \
            --margin "1 2" \
            "$title"
    fi
    
    echo "$content" | gum style --padding "1 2"
}

# Function to create a progress indicator
# Usage: show_progress_indicator "Processing..." 75
show_progress_indicator() {
    local message="$1"
    local percentage="$2"
    
    gum style --foreground 212 "$message: $percentage%"
}

# Function to display a tree structure
# Usage: show_tree "Root" "Child 1" "Child 2"
show_tree() {
    local items=("$@")
    
    for i in "${!items[@]}"; do
        if [ "$i" -eq 0 ]; then
            gum style --foreground 2 "📁 ${items[$i]}"
        else
            gum style --foreground 8 "  └─ ${items[$i]}"
        fi
    done
}

# Function to create a badge
# Usage: badge=$(create_badge "NEW" "red")
create_badge() {
    local text="$1"
    local color="${2:-red}"
    
    case "$color" in
        "red")
            gum style --foreground 1 --bold "[$text]"
            ;;
        "green")
            gum style --foreground 2 --bold "[$text]"
            ;;
        "blue")
            gum style --foreground 4 --bold "[$text]"
            ;;
        "yellow")
            gum style --foreground 3 --bold "[$text]"
            ;;
        *)
            gum style --foreground 212 --bold "[$text]"
            ;;
    esac
}

# Function to display a status indicator
# Usage: show_status "running" "Service is running"
show_status() {
    local status="$1"
    local message="$2"
    
    case "$status" in
        "running")
            gum style --foreground 2 "● $message"
            ;;
        "stopped")
            gum style --foreground 1 "● $message"
            ;;
        "warning")
            gum style --foreground 3 "● $message"
            ;;
        "unknown")
            gum style --foreground 8 "● $message"
            ;;
        *)
            gum style --foreground 212 "● $message"
            ;;
    esac
}

# Function to create a menu with icons
# Usage: choice=$(menu_with_icons "🛠️ Tools" "⚙️ Settings" "📊 Stats")
menu_with_icons() {
    gum choose "$@"
}

# Function to display a welcome message
# Usage: show_welcome "Welcome to the System"
show_welcome() {
    local message="$1"
    
    gum style \
        --border double \
        --border-foreground 212 \
        --align center \
        --width 80 \
        --margin "2 4" \
        "$message"
}

# Function to display a goodbye message
# Usage: show_goodbye "Goodbye!"
show_goodbye() {
    local message="$1"
    
    gum style \
        --border double \
        --border-foreground 212 \
        --align center \
        --width 80 \
        --margin "2 4" \
        "$message"
}

# Function to create a horizontal rule
# Usage: show_horizontal_rule
show_horizontal_rule() {
    echo ""
    gum style --foreground 8 "$(printf '─%.0s' {1..80})"
    echo ""
}

# Function to display a section header
# Usage: show_section "Configuration"
show_section() {
    local title="$1"
    
    echo ""
    gum style --foreground 212 --bold "▶ $title"
    echo ""
}

# Function to create a prompt with description
# Usage: value=$(prompt_with_desc "Enter name" "Your full name")
prompt_with_desc() {
    local prompt="$1"
    local desc="$2"
    
    echo "$desc" | gum style --foreground 8
    gum input --placeholder "$prompt"
}

# Function to display a list with numbers
# Usage: numbered_list=("Item 1" "Item 2" "Item 3")
#        show_numbered_list "${numbered_list[@]}"
show_numbered_list() {
    local items=("$@")
    
    for i in "${!items[@]}"; do
        gum style --foreground 12 "$((i + 1)). ${items[$i]}"
    done
}

# Function to create a simple dialog
# Usage: dialog=$(create_dialog "Question" "Answer")
create_dialog() {
    local question="$1"
    local answer="$2"
    
    gum style \
        --border rounded \
        --border-foreground 212 \
        --width 60 \
        --align center \
        "$question"
    echo ""
    gum style --foreground 2 "$answer"
}

# Function to display a file selector
# Usage: file=$(select_file "Select a file")
select_file() {
    local message="$1"
    
    gum file "${message:-Select a file}"
}

# Function to display a directory selector
# Usage: dir=$(select_directory "Select a directory")
select_directory() {
    local message="$1"
    
    gum file "${message:-Select a directory}" --directory
}

# Function to create a toast notification
# Usage: show_toast "Success!" "success"
show_toast() {
    local message="$1"
    local type="$2"
    
    case "$type" in
        "success")
            gum style --foreground 2 --bold "✓ $message"
            ;;
        "error")
            gum style --foreground 1 --bold "✗ $message"
            ;;
        "warning")
            gum style --foreground 3 --bold "⚠ $message"
            ;;
        *)
            gum style --foreground 212 --bold "ℹ $message"
            ;;
    esac
}

# Function to display a loading dots animation
# Usage: show_loading_dots "Loading"
show_loading_dots() {
    local message="$1"
    local duration="${2:-3}"
    
    for i in $(seq 1 "$duration"); do
        gum style --foreground 8 "$message$(printf ' %.0s' {1..$i})"
        sleep 0.5
        gum style --foreground 8 "$message$(printf ' %.0s' {1..$((i % 4))})"
        sleep 0.5
    done
}

# Function to create a progress bar with percentage
# Usage: show_progress_bar 75 "Progress"
show_progress_bar() {
    local percentage="$1"
    local message="$2"
    
    local filled=$((percentage / 5))
    local empty=$((20 - filled))
    
    local bar=""
    for i in $(seq 1 "$filled"); do
        bar="$bar█"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar░"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a countdown timer
# Usage: countdown_timer 5 "Starting"
countdown_timer() {
    local seconds="$1"
    local message="$2"
    
    for i in $(seq "$seconds" -1 1); do
        gum style --foreground 3 "$message: $i"
        sleep 1
    done
}

# Function to create a simple form
# Usage: form_data=$(create_form "Name" "Email" "Phone")
create_form() {
    local fields=("$@")
    local result=()
    
    for field in "${fields[@]}"; do
        local value=$(gum input --placeholder "Enter $field")
        result+=("$field: $value")
    done
    
    printf "%s\n" "${result[@]}"
}

# Function to display a matrix-style loading animation
# Usage: show_matrix_loading "Loading..."
show_matrix_loading() {
    local message="$1"
    
    gum spin --spinner matrix --title "$message" -- sleep 2
}

# Function to create a simple gauge
# Usage: show_gauge 50 "Usage"
show_gauge() {
    local percentage="$1"
    local label="$2"
    
    gum style --foreground 212 "$label: $percentage%"
}

# Function to display a blinking message
# Usage: show_blinking "Important!"
show_blinking() {
    local message="$1"
    
    gum style --foreground 1 --bold "$message"
}

# Function to create a simple alert
# Usage: show_alert "Warning: Something happened"
show_alert() {
    local message="$1"
    
    gum style \
        --border double \
        --border-foreground 1 \
        --foreground 1 \
        --bold \
        --width 80 \
        --align center \
        "⚠️  ALERT"
    echo ""
    gum style --foreground 1 "$message"
}

# Function to display a success banner
# Usage: show_success_banner "Operation completed successfully!"
show_success_banner() {
    local message="$1"
    
    gum style \
        --border double \
        --border-foreground 2 \
        --foreground 2 \
        --bold \
        --width 80 \
        --align center \
        "✅ SUCCESS"
    echo ""
    gum style --foreground 2 "$message"
}

# Function to display an info banner
# Usage: show_info_banner "Information about the system"
show_info_banner() {
    local message="$1"
    
    gum style \
        --border double \
        --border-foreground 4 \
        --foreground 4 \
        --bold \
        --width 80 \
        --align center \
        "ℹ️  INFORMATION"
    echo ""
    gum style --foreground 4 "$message"
}

# Function to create a simple tooltip
# Usage: tooltip=$(create_tooltip "Hover for info")
create_tooltip() {
    local text="$1"
    
    gum style --foreground 8 "💡 $text"
}

# Function to display a keyboard shortcut
# Usage: show_shortcut "Ctrl+C" "Exit"
show_shortcut() {
    local key="$1"
    local action="$2"
    
    gum style --foreground 8 "$key: $action"
}

# Function to create a simple badge with count
# Usage: badge_with_count=$(create_badge_with_count "Files" 5)
create_badge_with_count() {
    local text="$1"
    local count="$2"
    
    gum style --foreground 212 --bold "$text ($count)"
}

# Function to display a simple progress ring
# Usage: show_progress_ring 75 "Progress"
show_progress_ring() {
    local percentage="$1"
    local label="$2"
    
    # Simple progress ring using text
    local filled=$((percentage / 10))
    local empty=$((10 - filled))
    
    local ring=""
    for i in $(seq 1 "$filled"); do
        ring="$ring●"
    done
    for i in $(seq 1 "$empty"); do
        ring="$ring○"
    done
    
    gum style --foreground 212 "$label: $ring $percentage%"
}

# Function to create a simple loading animation with dots
# Usage: show_loading_dots_animation "Loading"
show_loading_dots_animation() {
    local message="$1"
    local duration="${2:-3}"
    
    for i in $(seq 1 "$duration"); do
        gum style --foreground 8 "$message$(printf ' %.0s' {1..$((i % 4))})"
        sleep 0.5
    done
}

# Function to display a simple spinner with custom message
# Usage: show_custom_spinner "Processing..." "spinner"
show_custom_spinner() {
    local message="$1"
    local spinner_type="${2:-dot}"
    
    gum spin --spinner "$spinner_type" --title "$message" -- sleep 1
}

# Function to create a simple progress bar with steps
# Usage: show_progress_steps 3 5 "Processing"
show_progress_steps() {
    local current="$1"
    local total="$2"
    local message="$3"
    
    local percentage=$((current * 100 / total))
    local filled=$((current * 20 / total))
    local empty=$((20 - filled))
    
    local bar=""
    for i in $(seq 1 "$filled"); do
        bar="$bar█"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar░"
    done
    
    gum style --foreground 212 "$message [$bar] $current/$total ($percentage%)"
}

# Function to display a simple loading animation with bouncing
# Usage: show_bouncing_loading "Loading"
show_bouncing_loading() {
    local message="$1"
    
    gum spin --spinner bounce --title "$message" -- sleep 2
}

# Function to create a simple progress bar with pulse
# Usage: show_pulse_progress 50 "Progress"
show_pulse_progress() {
    local percentage="$1"
    local message="$2"
    
    gum spin --spinner pulse --title "$message: $percentage%" -- sleep 1
}

# Function to display a simple loading animation with line
# Usage: show_line_loading "Loading"
show_line_loading() {
    local message="$1"
    
    gum spin --spinner line --title "$message" -- sleep 2
}

# Function to create a simple progress bar with dots
# Usage: show_dots_progress 75 "Progress"
show_dots_progress() {
    local percentage="$1"
    local message="$2"
    
    local dots=$((percentage / 5))
    local empty=$((20 - dots))
    
    local bar=""
    for i in $(seq 1 "$dots"); do
        bar="$bar•"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with mini dots
# Usage: show_mini_dots_loading "Loading"
show_mini_dots_loading() {
    local message="$1"
    
    gum spin --spinner minidot --title "$message" -- sleep 2
}

# Function to create a simple progress bar with points
# Usage: show_points_progress 60 "Progress"
show_points_progress() {
    local percentage="$1"
    local message="$2"
    
    local points=$((percentage / 4))
    local empty=$((25 - points))
    
    local bar=""
    for i in $(seq 1 "$points"); do
        bar="$bar•"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with globe
# Usage: show_globe_loading "Loading"
show_globe_loading() {
    local message="$1"
    
    gum spin --spinner globe --title "$message" -- sleep 2
}

# Function to create a simple progress bar with moon
# Usage: show_moon_progress 80 "Progress"
show_moon_progress() {
    local percentage="$1"
    local message="$2"
    
    local moons=$((percentage / 5))
    local empty=$((20 - moons))
    
    local bar=""
    for i in $(seq 1 "$moons"); do
        bar="$bar🌙"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with monkey
# Usage: show_monkey_loading "Loading"
show_monkey_loading() {
    local message="$1"
    
    gum spin --spinner monkey --title "$message" -- sleep 2
}

# Function to create a simple progress bar with hamburger
# Usage: show_hamburger_progress 90 "Progress"
show_hamburger_progress() {
    local percentage="$1"
    local message="$2"
    
    local burgers=$((percentage / 5))
    local empty=$((20 - burgers))
    
    local bar=""
    for i in $(seq 1 "$burgers"); do
        bar="$bar≡"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with jump
# Usage: show_jump_loading "Loading"
show_jump_loading() {
    local message="$1"
    
    gum spin --spinner jump --title "$message" -- sleep 2
}

# Function to create a simple progress bar with arrow
# Usage: show_arrow_progress 70 "Progress"
show_arrow_progress() {
    local percentage="$1"
    local message="$2"
    
    local arrows=$((percentage / 5))
    local empty=$((20 - arrows))
    
    local bar=""
    for i in $(seq 1 "$arrows"); do
        bar="$bar→"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with star
# Usage: show_star_loading "Loading"
show_star_loading() {
    local message="$1"
    
    gum spin --spinner star --title "$message" -- sleep 2
}

# Function to create a simple progress bar with star
# Usage: show_star_progress 85 "Progress"
show_star_progress() {
    local percentage="$1"
    local message="$2"
    
    local stars=$((percentage / 5))
    local empty=$((20 - stars))
    
    local bar=""
    for i in $(seq 1 "$stars"); do
        bar="$bar★"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with heart
# Usage: show_heart_loading "Loading"
show_heart_loading() {
    local message="$1"
    
    gum spin --spinner heart --title "$message" -- sleep 2
}

# Function to create a simple progress bar with heart
# Usage: show_heart_progress 95 "Progress"
show_heart_progress() {
    local percentage="$1"
    local message="$2"
    
    local hearts=$((percentage / 5))
    local empty=$((20 - hearts))
    
    local bar=""
    for i in $(seq 1 "$hearts"); do
        bar="$bar♥"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with fire
# Usage: show_fire_loading "Loading"
show_fire_loading() {
    local message="$1"
    
    gum spin --spinner fire --title "$message" -- sleep 2
}

# Function to create a simple progress bar with fire
# Usage: show_fire_progress 100 "Progress"
show_fire_progress() {
    local percentage="$1"
    local message="$2"
    
    local fires=$((percentage / 5))
    local empty=$((20 - fires))
    
    local bar=""
    for i in $(seq 1 "$fires"); do
        bar="$bar🔥"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with rainbow
# Usage: show_rainbow_loading "Loading"
show_rainbow_loading() {
    local message="$1"
    
    gum spin --spinner rainbow --title "$message" -- sleep 2
}

# Function to create a simple progress bar with rainbow
# Usage: show_rainbow_progress 100 "Progress"
show_rainbow_progress() {
    local percentage="$1"
    local message="$2"
    
    local rainbows=$((percentage / 5))
    local empty=$((20 - rainbows))
    
    local bar=""
    for i in $(seq 1 "$rainbows"); do
        bar="$bar🌈"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with clock
# Usage: show_clock_loading "Loading"
show_clock_loading() {
    local message="$1"
    
    gum spin --spinner clock --title "$message" -- sleep 2
}

# Function to create a simple progress bar with clock
# Usage: show_clock_progress 100 "Progress"
show_clock_progress() {
    local percentage="$1"
    local message="$2"
    
    local clocks=$((percentage / 5))
    local empty=$((20 - clocks))
    
    local bar=""
    for i in $(seq 1 "$clocks"); do
        bar="$bar🕐"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with weather
# Usage: show_weather_loading "Loading"
show_weather_loading() {
    local message="$1"
    
    gum spin --spinner weather --title "$message" -- sleep 2
}

# Function to create a simple progress bar with weather
# Usage: show_weather_progress 100 "Progress"
show_weather_progress() {
    local percentage="$1"
    local message="$2"
    
    local weathers=$((percentage / 5))
    local empty=$((20 - weathers))
    
    local bar=""
    for i in $(seq 1 "$weathers"); do
        bar="$bar☀️"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with music
# Usage: show_music_loading "Loading"
show_music_loading() {
    local message="$1"
    
    gum spin --spinner music --title "$message" -- sleep 2
}

# Function to create a simple progress bar with music
# Usage: show_music_progress 100 "Progress"
show_music_progress() {
    local percentage="$1"
    local message="$2"
    
    local musics=$((percentage / 5))
    local empty=$((20 - musics))
    
    local bar=""
    for i in $(seq 1 "$musics"); do
        bar="$bar🎵"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with game
# Usage: show_game_loading "Loading"
show_game_loading() {
    local message="$1"
    
    gum spin --spinner game --title "$message" -- sleep 2
}

# Function to create a simple progress bar with game
# Usage: show_game_progress 100 "Progress"
show_game_progress() {
    local percentage="$1"
    local message="$2"
    
    local games=$((percentage / 5))
    local empty=$((20 - games))
    
    local bar=""
    for i in $(seq 1 "$games"); do
        bar="$bar🎮"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with sports
# Usage: show_sports_loading "Loading"
show_sports_loading() {
    local message="$1"
    
    gum spin --spinner sports --title "$message" -- sleep 2
}

# Function to create a simple progress bar with sports
# Usage: show_sports_progress 100 "Progress"
show_sports_progress() {
    local percentage="$1"
    local message="$2"
    
    local sports=$((percentage / 5))
    local empty=$((20 - sports))
    
    local bar=""
    for i in $(seq 1 "$sports"); do
        bar="$bar⚽"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with emoji
# Usage: show_emoji_loading "Loading"
show_emoji_loading() {
    local message="$1"
    
    gum spin --spinner emoji --title "$message" -- sleep 2
}

# Function to create a simple progress bar with emoji
# Usage: show_emoji_progress 100 "Progress"
show_emoji_progress() {
    local percentage="$1"
    local message="$2"
    
    local emojis=$((percentage / 5))
    local empty=$((20 - emojis))
    
    local bar=""
    for i in $(seq 1 "$emojis"); do
        bar="$bar😊"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with animal
# Usage: show_animal_loading "Loading"
show_animal_loading() {
    local message="$1"
    
    gum spin --spinner animal --title "$message" -- sleep 2
}

# Function to create a simple progress bar with animal
# Usage: show_animal_progress 100 "Progress"
show_animal_progress() {
    local percentage="$1"
    local message="$2"
    
    local animals=$((percentage / 5))
    local empty=$((20 - animals))
    
    local bar=""
    for i in $(seq 1 "$animals"); do
        bar="$bar🐱"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with food
# Usage: show_food_loading "Loading"
show_food_loading() {
    local message="$1"
    
    gum spin --spinner food --title "$message" -- sleep 2
}

# Function to create a simple progress bar with food
# Usage: show_food_progress 100 "Progress"
show_food_progress() {
    local percentage="$1"
    local message="$2"
    
    local foods=$((percentage / 5))
    local empty=$((20 - foods))
    
    local bar=""
    for i in $(seq 1 "$foods"); do
        bar="$bar🍕"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with drink
# Usage: show_drink_loading "Loading"
show_drink_loading() {
    local message="$1"
    
    gum spin --spinner drink --title "$message" -- sleep 2
}

# Function to create a simple progress bar with drink
# Usage: show_drink_progress 100 "Progress"
show_drink_progress() {
    local percentage="$1"
    local message="$2"
    
    local drinks=$((percentage / 5))
    local empty=$((20 - drinks))
    
    local bar=""
    for i in $(seq 1 "$drinks"); do
        bar="$bar🍺"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with car
# Usage: show_car_loading "Loading"
show_car_loading() {
    local message="$1"
    
    gum spin --spinner car --title "$message" -- sleep 2
}

# Function to create a simple progress bar with car
# Usage: show_car_progress 100 "Progress"
show_car_progress() {
    local percentage="$1"
    local message="$2"
    
    local cars=$((percentage / 5))
    local empty=$((20 - cars))
    
    local bar=""
    for i in $(seq 1 "$cars"); do
        bar="$bar🚗"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with plane
# Usage: show_plane_loading "Loading"
show_plane_loading() {
    local message="$1"
    
    gum spin --spinner plane --title "$message" -- sleep 2
}

# Function to create a simple progress bar with plane
# Usage: show_plane_progress 100 "Progress"
show_plane_progress() {
    local percentage="$1"
    local message="$2"
    
    local planes=$((percentage / 5))
    local empty=$((20 - planes))
    
    local bar=""
    for i in $(seq 1 "$planes"); do
        bar="$bar✈️"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with boat
# Usage: show_boat_loading "Loading"
show_boat_loading() {
    local message="$1"
    
    gum spin --spinner boat --title "$message" -- sleep 2
}

# Function to create a simple progress bar with boat
# Usage: show_boat_progress 100 "Progress"
show_boat_progress() {
    local percentage="$1"
    local message="$2"
    
    local boats=$((percentage / 5))
    local empty=$((20 - boats))
    
    local bar=""
    for i in $(seq 1 "$boats"); do
        bar="$bar🚢"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with train
# Usage: show_train_loading "Loading"
show_train_loading() {
    local message="$1"
    
    gum spin --spinner train --title "$message" -- sleep 2
}

# Function to create a simple progress bar with train
# Usage: show_train_progress 100 "Progress"
show_train_progress() {
    local percentage="$1"
    local message="$2"
    
    local trains=$((percentage / 5))
    local empty=$((20 - trains))
    
    local bar=""
    for i in $(seq 1 "$trains"); do
        bar="$bar🚂"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with bike
# Usage: show_bike_loading "Loading"
show_bike_loading() {
    local message="$1"
    
    gum spin --spinner bike --title "$message" -- sleep 2
}

# Function to create a simple progress bar with bike
# Usage: show_bike_progress 100 "Progress"
show_bike_progress() {
    local percentage="$1"
    local message="$2"
    
    local bikes=$((percentage / 5))
    local empty=$((20 - bikes))
    
    local bar=""
    for i in $(seq 1 "$bikes"); do
        bar="$bar🚲"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple loading animation with bus
# Usage: show_bus_loading "Loading"
show_bus_loading() {
    local message="$1"
    
    gum spin --spinner bus --title "$message" -- sleep 2
}

# Function to create a simple progress bar with bus
# Usage: show_bus_progress 100 "Progress"
show_bus_progress() {
    local percentage="$1"
    local message="$2"
    
    local buses=$((percentage / 5))
    local empty=$((20 - buses))
    
    local bar=""
    for i in $(seq 1 "$buses"); do
        bar="$bar🚌"
    done
    for i in $(seq 1 "$empty"); do
        bar="$bar·"
    done
    
    gum style --foreground 212 "$message [$bar] $percentage%"
}

# Function to display a simple