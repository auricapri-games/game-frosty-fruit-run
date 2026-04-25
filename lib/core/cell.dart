/// What occupies a single tile of the maze grid.
enum Cell {
  /// Walkable empty floor.
  floor,

  /// Permanent stone wall — never breakable.
  wall,

  /// Player-placed ice block — breakable by player, blocks enemies.
  ice,

  /// Active fruit — picking it up scores a point.
  fruit,
}
