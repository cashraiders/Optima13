import Foundation

extension NoriHandbookEdition {
    nonisolated static let pocketEdition = NoriHandbookEdition(schemaVersion: 1, techniques: [
        NoriPrepTechnique(
            id: "cucumber-batons", group: .board,
            title: "Square cucumber batons",
            cue: "Give the filling a straight edge that runs the length of the roll.",
            steps: [
                "Trim the cucumber to the width of your nori. Quarter it lengthwise and cut away the watery seed core.",
                "Set each quarter flat-side down. Slice even batons, then line them up end to end to check the length.",
                "Blot the cut surfaces before arranging the batons on the rice.",
            ]
        ),
        NoriPrepTechnique(
            id: "avocado-fan", group: .board,
            title: "Fan an avocado",
            cue: "Keep the slices together so the topping moves as one piece.",
            steps: [
                "Scoop a peeled avocado half onto the board and place its flat face down.",
                "Cut thin parallel slices across the half. Keep the slices touching and gently slide them into a fan.",
                "Lift the fan with a wide, flat utensil and lay it along the top of the roll.",
            ]
        ),
        NoriPrepTechnique(
            id: "shiitake-ribbons", group: .board,
            title: "Cut mushroom ribbons",
            cue: "Even strips keep cooked mushroom filling from pulling out of the roll.",
            steps: [
                "Drain the cooked shiitake caps and blot off excess cooking liquid.",
                "Place each cap flat on the board. Slice across it in narrow, even ribbons.",
                "Lay a small row of ribbons alongside the other fillings, overlapping short pieces.",
            ]
        ),
        NoriPrepTechnique(
            id: "rice-layer", group: .mat,
            title: "Spread a rice layer",
            cue: "A thin, even layer leaves room for the center of the roll.",
            steps: [
                "Place the nori rough-side up with its long edge facing you.",
                "Using lightly moistened fingertips, distribute small mounds of rice across the sheet.",
                "Join the mounds with a light touch. For nori-out rolls, leave a narrow strip clear along the far edge.",
            ]
        ),
        NoriPrepTechnique(
            id: "first-turn", group: .mat,
            title: "Make the first turn",
            cue: "The first fold holds loose fillings in place.",
            steps: [
                "Arrange the fillings in one low line across the near third of the rice.",
                "Lift the near edge of the mat with your thumbs. Use your fingertips to keep the filling line together.",
                "Bring the near edge just over the fillings. Draw the mat forward as you complete the roll, keeping the mat outside.",
            ]
        ),
        NoriPrepTechnique(
            id: "inside-out", group: .mat,
            title: "Turn the rice outward",
            cue: "Flip the sheet as a unit before adding the filling.",
            steps: [
                "Cover a clean rolling mat with food-safe film and spread an even rice layer over the nori.",
                "Place your palm lightly against the rice. Lift and turn the sheet so the nori faces up.",
                "Lay the fillings near the edge. Roll with the mat and release the film before transferring the roll.",
            ]
        ),
        NoriPrepTechnique(
            id: "even-slices", group: .pass,
            title: "Portion an even roll",
            cue: "Bisect the roll before dividing each half into equal pieces.",
            steps: [
                "Set the roll seam-side down on a stable board.",
                "With a clean, lightly moistened knife, slice through the center in one controlled drawing motion.",
                "For eight pieces, cut both halves into quarters, then halve each quarter. Wipe the blade between cuts.",
            ]
        ),
        NoriPrepTechnique(
            id: "plating-line", group: .pass,
            title: "Set a service row",
            cue: "Keep the cut faces visible and the ticket easy to match.",
            steps: [
                "Compare the roll, portion count and any requested changes with the ticket.",
                "Turn each piece cut-side up. Leave just enough space for a server to lift a piece cleanly.",
                "Put the garnish alongside the row and keep the ticket with the plate until handoff.",
            ]
        ),
        NoriPrepTechnique(
            id: "nori-cone", group: .mat,
            title: "Fold a hand roll",
            cue: "A diagonal filling line gives a hand roll its cone shape.",
            steps: [
                "Hold a half sheet of nori horizontally, rough-side up, and spread rice over the left half.",
                "Set the fillings on the rice at an angle from the lower left toward the upper center.",
                "Bring the lower-left corner up around the fillings. Wrap the remaining nori around the cone and serve.",
            ]
        ),
        NoriPrepTechnique(
            id: "scallion-curls", group: .board,
            title: "Cut scallion ribbons",
            cue: "Fine ribbons make a light garnish for a finished plate.",
            steps: [
                "Trim the root end and separate the dark green stalk from the pale section.",
                "Split the green stalk lengthwise and open it flat against the board.",
                "Slice lengthwise into fine ribbons and lift a small loose bundle onto the plate.",
            ]
        ),
        NoriPrepTechnique(
            id: "sesame-finish", group: .pass,
            title: "Dress the outer rice",
            cue: "A measured sprinkle keeps the rice texture visible.",
            steps: [
                "Set the finished inside-out roll on a clean mat before cutting.",
                "Sprinkle the chosen seeds across the top and turn the roll to coat the sides.",
                "Wrap the mat loosely around the roll and give it a light press so the seeds stay in place during slicing.",
            ]
        ),
        NoriPrepTechnique(
            id: "ticket-handoff", group: .pass,
            title: "Call the handoff",
            cue: "Close the ticket when the correct plate leaves the pass.",
            steps: [
                "Read the station, roll name and quantity from the open ticket.",
                "Place completed portions together and confirm the plate matches any changes recorded for the order.",
                "Hand the plate to the person collecting it, then mark the ticket served.",
            ]
        ),
    ])
}
