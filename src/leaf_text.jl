using Printf, Random

const LEAF_KEYS = vcat(["phase", "actor", "mask", "round", "turn", "cur", "first", "dphase", "pcp", "s1", "s2",
    "game_over", "winner", "no_goal_turns"],
    ["p$(p)_" * c for p in 1:2 for c in ("food", "hand", "bonus", "board", "board_order", "cubes", "nectar", "goal_pts",
                                          "pending_discards", "actions_used", "cubes_by_hab")],
    ["tray", "feeder", "feeder_out", "deck_len", "deck_next5", "discard", "bonus_deck_len", "bonus_discard", "goals",
     "pck", "pct", "valid", "setup_player", "setup_kept", "setup_bonus_sel", "setup_kept_cards", "setup_kept_foods",
     "pchoices", "food_sel_remaining", "food_sel_choices", "pending_food_bonus", "gain_food_amount",
     "lay_eggs_amount", "egg_place_remaining", "egg_discard_remaining", "egg_discard_target", "egg_bonus_used",
     "draw_cards_amount", "draw_card_remaining", "draw_sel_remaining", "pending_draw_bonus", "pending_egg_cost",
     "pending_play_bird", "ppb_habitat", "ppb_hand_idx", "pf_cost", "pf_habitat", "pf_card", "pf_remaining",
     "pf_wild_remaining", "pf_is_or", "pf_selection", "food_gained_turn", "eggs_laid_turn", "end_phase_player",
     "end_phase_bird", "activated_teals", "activated_yellows", "activation_habitat", "activation_column",
     "pending_power_bird", "pink_queue", "pink_trigger_action", "last_action_type", "resume_brown", "turn_start_tucked",
     "tucked_discarded", "pink_used_p1", "pink_used_p2", "draw_sel_choices"])

function leaf_body(H, C, g)
    d = digest(H, C, g)
    io = IOBuffer()
    for k in LEAF_KEYS
        print(io, k, ',', d[k], '\n')
    end
    haskey(d, "temp_cards") && print(io, "temp_cards,", d["temp_cards"], '\n')
    for k in FAN_FIELDS
        haskey(d, k) && print(io, k, ',', d[k], '\n')
    end
    h0 = gi(H, g, F_DECK_HEAD)
    print(io, "deck,", jl(gi(H, g, iDECK(h0 + k - 1)) for k in 1:gi(H, g, F_DECK_N)), '\n')
    print(io, "bonus_deck,", jl(gi(H, g, iBDECKA(k)) for k in 1:gi(H, g, F_BDECK_N)), '\n')
    print(io, "rng_game,", H.U[g, U_RNG], '\n', "rng_resh,", H.U[g, U_RESH], '\n')
    return String(take!(io))
end

legal_list(S, C, g) = (m = legal_mask(S, C, g); [a for a in 1:NUM_ACTIONS if (m[(a - 1) >> 6 + 1] >> ((a - 1) & 63)) & 1 == 1])
