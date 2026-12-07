extends Control

const QUESTIONS := [
    {
        "title": "Room 1 — Freedom Hall",
        "question": "A student peacefully shares an opinion. Which amendment protects freedom of speech?",
        "answers": ["1st Amendment", "2nd Amendment", "4th Amendment", "8th Amendment"],
        "correct": 0,
        "explain": "The First Amendment protects freedoms including speech, religion, press, assembly, and petition."
    },
    {
        "title": "Room 2 — Liberty Armory",
        "question": "Which amendment protects the right to keep and bear arms?",
        "answers": ["1st Amendment", "2nd Amendment", "5th Amendment", "6th Amendment"],
        "correct": 1,
        "explain": "The Second Amendment protects the right to keep and bear arms."
    },
    {
        "title": "Room 3 — Home District",
        "question": "Which amendment limits the quartering of soldiers in private homes?",
        "answers": ["2nd Amendment", "3rd Amendment", "4th Amendment", "7th Amendment"],
        "correct": 1,
        "explain": "The Third Amendment restricts the quartering of soldiers in private homes."
    },
    {
        "title": "Room 4 — Search Street",
        "question": "Which amendment protects people against unreasonable searches and seizures?",
        "answers": ["1st Amendment", "3rd Amendment", "4th Amendment", "8th Amendment"],
        "correct": 2,
        "explain": "The Fourth Amendment protects against unreasonable searches and seizures. Warrants generally require probable cause."
    },
    {
        "title": "Room 5 — Rights Court",
        "question": "Which amendment protects against being forced to testify against yourself in a criminal case?",
        "answers": ["4th Amendment", "5th Amendment", "6th Amendment", "9th Amendment"],
        "correct": 1,
        "explain": "The Fifth Amendment includes protection against compelled self-incrimination."
    },
    {
        "title": "Room 6 — Trial Tower",
        "question": "Which amendment guarantees important criminal-trial rights, including a speedy and public trial?",
        "answers": ["5th Amendment", "6th Amendment", "7th Amendment", "10th Amendment"],
        "correct": 1,
        "explain": "The Sixth Amendment protects rights of people accused in criminal prosecutions, including a speedy and public trial."
    },
    {
        "title": "Room 7 — Jury Chamber",
        "question": "Which amendment protects the right to a jury trial in certain federal civil cases?",
        "answers": ["4th Amendment", "6th Amendment", "7th Amendment", "8th Amendment"],
        "correct": 2,
        "explain": "The Seventh Amendment preserves jury-trial rights in certain federal civil cases."
    },
    {
        "title": "Room 8 — Justice Vault",
        "question": "Which amendment prohibits excessive bail and cruel and unusual punishments?",
        "answers": ["5th Amendment", "6th Amendment", "8th Amendment", "10th Amendment"],
        "correct": 2,
        "explain": "The Eighth Amendment prohibits excessive bail, excessive fines, and cruel and unusual punishments."
    }
]

var room_index := 0
var keys := 0
var score := 0
var answered_correctly := false

var title_label: Label
var progress_label: Label
var question_label: Label
var feedback_label: Label
var explanation_label: Label
var score_label: Label
var answer_buttons: Array[Button] = []
var continue_button: Button
var card: PanelContainer

func _ready() -> void:
    _build_ui()
    _show_room()

func _build_ui() -> void:
    var background := ColorRect.new()
    background.color = Color("#151d2b")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var outer := VBoxContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("separation", 14)
    outer.add_theme_constant_override("margin_left", 42)
    outer.add_theme_constant_override("margin_right", 42)
    outer.add_theme_constant_override("margin_top", 28)
    outer.add_theme_constant_override("margin_bottom", 28)
    add_child(outer)

    var heading := Label.new()
    heading.text = "BILL OF RIGHTS  •  ESCAPE ROOM"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 27)
    heading.add_theme_color_override("font_color", Color("#f5d78e"))
    outer.add_child(heading)

    var top_row := HBoxContainer.new()
    outer.add_child(top_row)

    progress_label = Label.new()
    progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    progress_label.add_theme_font_size_override("font_size", 17)
    top_row.add_child(progress_label)

    score_label = Label.new()
    score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    score_label.add_theme_font_size_override("font_size", 17)
    top_row.add_child(score_label)

    card = PanelContainer.new()
    card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    card.add_theme_stylebox_override("panel", _panel_style())
    outer.add_child(card)

    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 13)
    card.add_child(content)

    title_label = Label.new()
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 25)
    title_label.add_theme_color_override("font_color", Color("#f5d78e"))
    content.add_child(title_label)

    question_label = Label.new()
    question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    question_label.add_theme_font_size_override("font_size", 20)
    question_label.custom_minimum_size.y = 75
    content.add_child(question_label)

    var answers_grid := GridContainer.new()
    answers_grid.columns = 2
    answers_grid.add_theme_constant_override("h_separation", 12)
    answers_grid.add_theme_constant_override("v_separation", 12)
    content.add_child(answers_grid)

    for i in range(4):
        var button := Button.new()
        button.custom_minimum_size = Vector2(0, 58)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.add_theme_font_size_override("font_size", 17)
        button.pressed.connect(_on_answer_pressed.bind(i))
        answers_grid.add_child(button)
        answer_buttons.append(button)

    feedback_label = Label.new()
    feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    feedback_label.add_theme_font_size_override("font_size", 19)
    content.add_child(feedback_label)

    explanation_label = Label.new()
    explanation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    explanation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    explanation_label.add_theme_font_size_override("font_size", 15)
    explanation_label.add_theme_color_override("font_color", Color("#cbd5e1"))
    content.add_child(explanation_label)

    continue_button = Button.new()
    continue_button.text = "Unlock Next Room  →"
    continue_button.custom_minimum_size.y = 52
    continue_button.add_theme_font_size_override("font_size", 19)
    continue_button.pressed.connect(_on_continue_pressed)
    continue_button.hide()
    content.add_child(continue_button)

    var hint := Label.new()
    hint.text = "Answer correctly to earn a key and unlock the next room."
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", Color("#9aa9bd"))
    outer.add_child(hint)

func _panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#253247")
    style.border_color = Color("#53657d")
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    style.set_content_margin_all(24)
    return style

func _show_room() -> void:
    if room_index >= QUESTIONS.size():
        _show_victory()
        return

    answered_correctly = false
    var data: Dictionary = QUESTIONS[room_index]
    title_label.text = data["title"]
    question_label.text = data["question"]
    progress_label.text = "ROOM %d / %d" % [room_index + 1, QUESTIONS.size()]
    score_label.text = "Keys: %d     Score: %d" % [keys, score]
    feedback_label.text = ""
    explanation_label.text = ""
    continue_button.hide()

    for i in range(4):
        answer_buttons[i].text = data["answers"][i]
        answer_buttons[i].disabled = false
        answer_buttons[i].show()

func _on_answer_pressed(choice: int) -> void:
    if answered_correctly:
        return

    var data: Dictionary = QUESTIONS[room_index]
    if choice == int(data["correct"]):
        answered_correctly = true
        keys += 1
        score += 10
        feedback_label.text = "Correct! You found a key."
        feedback_label.add_theme_color_override("font_color", Color("#8ee6a5"))
        explanation_label.text = data["explain"]
        for button in answer_buttons:
            button.disabled = true
        continue_button.show()
        score_label.text = "Keys: %d     Score: %d" % [keys, score]
    else:
        feedback_label.text = "Not quite! Try another answer."
        feedback_label.add_theme_color_override("font_color", Color("#ffadad"))

func _on_continue_pressed() -> void:
    room_index += 1
    _show_room()

func _show_victory() -> void:
    title_label.text = "YOU ESCAPED!"
    question_label.text = "Congratulations! You completed all 8 rooms and reviewed 8 parts of the Bill of Rights."
    progress_label.text = "ALL ROOMS COMPLETE"
    score_label.text = "Keys: %d / 8     Score: %d / 80" % [keys, score]
    feedback_label.text = "You are a Bill of Rights Defender!"
    feedback_label.add_theme_color_override("font_color", Color("#8ee6a5"))
    explanation_label.text = "You can restart to play again and review the amendments."
    for button in answer_buttons:
        button.hide()
    continue_button.text = "Play Again"
    continue_button.show()
    continue_button.pressed.disconnect(_on_continue_pressed)
    continue_button.pressed.connect(_restart_game)

func _restart_game() -> void:
    room_index = 0
    keys = 0
    score = 0
    continue_button.pressed.disconnect(_restart_game)
    continue_button.pressed.connect(_on_continue_pressed)
    continue_button.text = "Unlock Next Room  →"
    for button in answer_buttons:
        button.show()
    _show_room()
