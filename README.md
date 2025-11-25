# Family-Feud-Night
## tvOS Quiz App – Interactive Multi-Category Quiz Experience - IT22306890_MADD_Assessment-02
A tvOS interactive quiz game prototype featuring categories, age filters, multiplayer support, and animated UI, built for the Advanced Mobile App Development assessment.

---

## ✨ Overview
This tvOS Quiz App is designed for large-screen experiences, offering interactive quizzes with vibrant visuals, big-screen-friendly layouts, and smooth animations. It showcases core tvOS development skills, including focus management, gesture handling, and optimized UI for television interfaces.

---

## Screenshots

### Home Page
<img width="400" alt="homepage" src="https://github.com/user-attachments/assets/56cb7e5a-83f2-4ec2-9d64-5c5328f3a530" />

### Instructions
<img width="400" alt="instructions" src="https://github.com/user-attachments/assets/da1da755-f828-4628-8a12-c7d3fd6dd353" />

### Add players page 
 <img width="400" alt="add players page" src="https://github.com/user-attachments/assets/1a037d3a-13e5-41cd-954f-760c5065799a" />
 
### Categories and Age range 
<img width="400"  alt="catogories and age range" src="https://github.com/user-attachments/assets/c46801cb-6936-4986-9c30-feff8829aa49" />

### Questions displaying page
<img width="400" alt="questions displaying page" src="https://github.com/user-attachments/assets/71d63a28-5532-4ed7-997d-bac89627274d" />

### Final score page
<img width="400" alt="final score page" src="https://github.com/user-attachments/assets/e6273e22-77ff-4acc-91c2-d43e52a64395" />

---

## Purpose & Target Audience
**Purpose:** To create an engaging living-room quiz experience demonstrating advanced SwiftUI/tvOS development techniques.  

**Target users:**
- Families & friends playing together
- Kids needing age-friendly quizzes
- Anyone wanting a fun TV-based quiz app
  
---

## Key Features
- Interactive UI with animations, stickers & sparkles
- Category selection & child-safe age filtering
- Multiplayer mode (equal turns for each player)
- Up to 5 questions per category
- tvOS focus engine support for smooth navigation
- Exit, Play Again & Share functionality

---

## Tech Stack

| Component    | Technology                                  |
| ------------ | ------------------------------------------- |
| Language     | Swift                                       |
| Framework    | SwiftUI                                     |
| Platform     | tvOS SDK                                    |
| Architecture | MVVM                                        |
| IDE          | Xcode 15+                                   |
| Tools        | Animations, Focus Engine, Custom Components |


---

## How to Build & Run

1. Open the project in Xcode 15 or newer
2. Select Apple TV Simulator or a physical Apple TV
3. Run the app using: Cmd + R

---

## Testing & Debugging

- Verify category & age-range transitions
- Test multiplayer mode (even question distribution)
- Check focus engine behavior on all buttons
- Validate animations & spacing on large screens
- Test functional buttons: Exit, Play Again, Share

---

## 📁 Project Structure

├── Models

│   └── Question.swift

│
├── ViewModels

│   └── QuizViewModel.swift

│
├── Views

│   ├── HomeView.swift

│   ├── CategorySelectionView.swift

│   ├── AgeSelectionView.swift

│   ├── QuizView.swift

│   ├── ResultView.swift

│   └── Components/

│       ├── CustomButton.swift

│       ├── AnimatedStickers.swift

│       └── SparkleEffects.swift

│
└── Resources

    ├── Assets.xcassets
    
    └── QuestionData.json
    
---

## AI-Assisted Development Notes
 
 AI tools such as ChatGPT were used to:

- Improve UI polish and animations
- Structure documentation headers
- Organize MVVM components
- Generate button and transition ideas
- Assist with debugging layout overlaps

---

##  Design Decisions

- Oversized buttons & spacing for TV screens
- Smooth focus-engine transitions
- Animated stickers for fun engagement
- 5-question limit for quick sessions
- MVVM structure for clean organization 

---

## Future Enhancements

- Add sound effects
- Add theme customization
- Add global scoreboard with player history
- Add more question packs via remote JSON
- Add voice-input support for Siri Remote

---

## Author
**Bhagya Deepathi Pathirana — IT22306890**

---

## License
This project is academic coursework and is **not licensed for commercial use**.

