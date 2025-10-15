# AdiBags_Ascension

An AdiBags filter addon specifically designed for Ascension WoW, providing enhanced item categorization and visual indicators for better inventory management.

## Features

### Base Features
- **Ascension-specific Item Filtering**: Automatically categorizes items specific to Ascension WoW
- **Mythic+ Item Detection**: Identifies and groups Mythic+ items with `@Mythic` descriptions
- **Tier Token Recognition**: Separates tier tokens into their own category
- **Mystic Enchants by Class**: Automatically categorizes Mystic Enchants by class (Hunter ME, Warrior ME, etc.) for easy organization
- **Tools Category**: Groups various tools and utility items used in Ascension
- **Vanity Items**: Separates vanity items (quality 6) into appropriate categories
- **Configurable Categories**: Option to group transmog items in their own category or keep them with regular equipment

### Enhanced Features (v1.3)
- **Configurable Transmog Indicators**: Choose between three display modes for uncollected transmog items:
  - **Spinning Star Overlay**: Bright white star with smooth rotation animation
  - **Letter "T" Indicator**: Bold white "T" with outline in the top-right corner
  - **Both Indicators**: Display both the overlay and letter simultaneously
- **Smart Transmog Detection**: Automatically identifies weapons and armor that haven't been collected for transmog
- **Customizable Appearance**: Configure indicator colors (for overlay mode) through AdiBags options
- **Non-intrusive Design**: Indicators are positioned to be visible without obscuring item details

## Item Categories

The addon creates the following categories:

- **Mythic+**: Items with Mythic+ descriptions
- **Tier Token**: Tier set tokens
- **[Class]**: Mystic Enchants automatically categorized by class (e.g., "Hunter", "Warrior", "Mage")
- **Tools**: Various utility items and tools
- **Transmog**: Uncollected transmog items (configurable)
- **Vanity**: Vanity items
- **Ascension**: Other Ascension-specific items

### Mystic Enchants Class Detection

Mystic Enchants are automatically organized by their class requirement. The addon extracts the class information directly from the item's description and creates separate categories for each class using a clean format (e.g., "Hunter", "Warrior", "Mage"). This makes it easy to:

- Quickly identify which Mystic Enchants are for specific classes
- Keep your inventory organized when collecting enchants for multiple characters
- Save space in the category header while maintaining clarity

## Configuration

Access the configuration through AdiBags settings:

- **Group Transmog in own category**: Toggle whether transmog items appear in their own "Transmog" category or remain in their equipment categories while still showing the visual indicator
- **Transmog Indicator Mode**: Choose how to display uncollected transmog indicators:
  - **Overlay only**: Spinning star animation
  - **Letter only**: Bold white "T" in top-right corner
  - **Both**: Display both indicators simultaneously
- **Overlay Color**: Customize the color of the spinning star overlay (only available when using overlay mode)

## Installation

1. Ensure you have AdiBags installed
2. Place the AdiBags_Ascension folder in your `Interface/AddOns/` directory
3. Enable the addon in your addon manager
4. Configure the filter settings through AdiBags options

## Dependencies

- **AdiBags**: This addon requires AdiBags to function

## Version History

### v1.3

- **Configurable Transmog Indicator Modes**: Added three display options for transmog indicators
- **Letter "T" Indicator**: New bold white "T" with outline as an alternative to the spinning overlay
- **Flexible Display Options**: Choose between overlay only, letter only, or both indicators
- **Improved Configuration UI**: Color picker dynamically disables when using letter-only mode
- **Position Refinement**: Optimized letter indicator positioning for better visibility

### v1.2

- **Mystic Enchants Class Categorization**: Automatically separates Mystic Enchants by class
- **Clean Category Names**: Uses class name only (e.g., "Hunter", "Warrior") for minimal, clean display
- **Smart Class Detection**: Extracts class information directly from item descriptions
- Improved organization for collectors managing enchants for multiple characters

### v1.1

- Added transmog visual indicator system
- Bright white star overlay for uncollected transmog items
- Smooth rotation animation for better visibility
- Improved transmog detection logic
- Bug fixes and code cleanup

### v1.0

- Initial release with basic Ascension item filtering
- Mythic+, Tier Token, and Mystic Enchant categorization
- Tools and Vanity item grouping
- Configurable transmog categorization

## Author

Original Author: Szyler  
Enhanced by: zavahcodes

## License

This addon is provided as-is for the Ascension WoW community.
