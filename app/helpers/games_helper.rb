module GamesHelper
  def hangman_drawing(wrong_count)
    stages = [
      # 0 wrong
      %q(
        .
        ------
        |    |
        |
        |
        |
        |
      ------
      ),
      # 1 wrong
      %q(
        .
        ------
        |    |
        |    O
        |
        |
        |
      ------
      ),
      # 2 wrong
      %q(
        .
        ------
        |    |
        |    O
        |    |
        |
        |
      ------
      ),
      # 3 wrong
      %q(
        .
        ------
        |    |
        |    O
        |    |\
        |
        |
      ------
      ),
      # 4 wrong
      %q(
        .
        ------
        |    |
        |    O
        |   /|\
        |
        |
      ------
      ),
      # 5 wrong
      %q(
        .
        ------
        |    |
        |    O
        |   /|\
        |    \
        |
      ------
      ),
      # 6 wrong (game over)
      %q(
        .
        ------
        |    |
        |    O
        |   /|\
        |   / \
        |
      ------
      )
    ]

    stage_index = [wrong_count, stages.length - 1].min
    stages[stage_index]
  end
end
