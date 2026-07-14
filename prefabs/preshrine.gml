if(prefab_loading){
    prefab_name = "preshrine"
    prefab_frame = sFrameAdventure
    prefab_frame_index = 15
    prefab_floor = sHubFloor
    prefab_floor_index = 4
    prefab_music = musShrine
    prefab_music_is_side = true
    return
}

var prefabs = ["shrine 3keys", "shrine sacrifice", "shrine money", "shrine fight"]
prefab_do(prefabs[global.ap_shrine_index])