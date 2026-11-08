export-env {
  if (which opam | is-not-empty) {
    $env.OPAM_SHELL = "nu"
    let opam_hook = {
      condition: { "OPAM_SHELL" in $env }
      code: { update-opam-env }
    }
    add-hook hooks.pre_prompt $opam_hook
  }
}

def --env add-hook [field: cell-path new_hook: any] {
  let old_config = $env.config? | default {}
  let old_hooks = $old_config | get --optional $field | default []
  let new_hooks = $old_hooks ++ [$new_hook]
  $env.config = $old_config | upsert $field $new_hooks
}

def --env update-env [] {
  for $opam in $in {
    if $opam.var == 'PATH' {
      $env.PATH = ($opam.val | split row (char esep))
    } else {
      load-env {($opam.var): $opam.val}
    }
  }
}

def --env update-opam-env [] {
  ^opam env --shell=sh
    | lines
    | parse "{var}='{val}'; export {_};"
    | update-env
}
