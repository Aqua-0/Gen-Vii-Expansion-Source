effect_shell_side_arm:
    /*
     * Photon Geyser's native handler supplies the Gen VII dynamic category
     * path.  Shell Side Arm consequently uses the user's attacking stats,
     * while Tera Blast uses the same non-Terastalized rule.
     */
    b       allow_move_event
