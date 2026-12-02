export def popup [...files: path] {
  let files = $files | each {|file| glob $file } | flatten;

  let args = if ($files | length) > 1 {
    ["-A" ...$files]
  } else {
    $files
  }

  ^dragon-drop -x ...$args
}

export def start-zellij [session?: string] {
  if 'ZELLIJ' in ($env | columns) { return }
  ^zellij

  if (
    'ZELLIJ_AUTO_EXIT' in ($env | columns) and
    $env.ZELLIJ_AUTO_EXIT == 'true'
  ) {
    exit
  }
}
