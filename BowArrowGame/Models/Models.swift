import SwiftUI

struct Arrow: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var rotation: CGFloat = 0
    var life: CGFloat = 0
}

struct Target: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    var radius: CGFloat
}

struct HitEffect: Identifiable {
    let id = UUID()
    var position: CGPoint
    var startTime: CFTimeInterval
}

struct AvatarOption: Identifiable {
    let id: String
    let nameKey: String
    let imageName: String
}

let avatarOptions: [AvatarOption] = [
    AvatarOption(id: "default", nameKey: "avatar_default", imageName: "avatar_default"),
    AvatarOption(id: "man", nameKey: "avatar_man", imageName: "avatar_man"),
    AvatarOption(id: "man1", nameKey: "avatar_man1", imageName: "avatar_man1"),
    AvatarOption(id: "man3", nameKey: "avatar_man3", imageName: "avatar_man3")
]
