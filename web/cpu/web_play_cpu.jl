include(joinpath(@__DIR__, "..", "web_play.jl"))

abspath(PROGRAM_FILE) == (@__FILE__) && wp_main(ARGS)
