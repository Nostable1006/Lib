-- ==============================================================================
-- HÀM THỰC THI CHIÊU THỨC: HƯ THỨC: TỬ (CHUẨN TÂM NGẮM, KHÔNG LỆCH, KHÔNG TRỌNG LỰC)
-- ==============================================================================
InitGameAPI()
GameVmTriggerInit()

function huThucTuClean()
    threadpool:work(function()
        
        print("[Hư Thức Tử]")
        if not ClientCurGame or not ClientCurGame:isInGame() then
            print("[Hư Thức Tử] LỖI: Người chơi chưa vào phòng game!")
            ShowGameTipsWithoutFilter("#cFF7aadHãy vào phòng trước")
            return
        end

        local myUin = AccountManager:getUin()
        if not myUin then
            print("[Hư Thức Tử] LỖI: Không lấy được UIN người chơi!")
            ShowGameTipsWithoutFilter("#cff0000Không lấy được UIN người chơi")
            return
        end

        -- 2. Lấy tọa độ nhân vật
        local raw_x, raw_y, raw_z = CurMainPlayer:getPosition(0, 0, 0)
        if not raw_x then
            print("[Hư Thức Tử] LỖI: Không lấy được tọa độ nhân vật!")
            ShowGameTipsWithoutFilter("#cff0000Không lấy được tọa độ nhân vật")
            return
        end
        local my_x, my_y, my_z = raw_x / 100, raw_y / 100, raw_z / 100

        -- 3. Lấy vị trí ngắm
        local aim_ok, ret, aim_x, aim_y, aim_z = pcall(function()
            return GameVM.Player:getAimPos(myUin)
        end)

        if not aim_ok or ret ~= 0 or aim_x == nil or aim_y == nil or aim_z == nil then
            aim_x, aim_y, aim_z = my_x, my_y + 1, my_z - 5
        end

        local look_dx = aim_x - my_x
        local look_dy = aim_y - (my_y + 0.5)
        local look_dz = aim_z - my_z
        local look_len = math.sqrt(look_dx*look_dx + look_dy*look_dy + look_dz*look_dz)
        if look_len < 0.0001 then look_len = 1 end
        
        local forward_x = look_dx / look_len
        local forward_y = look_dy / look_len
        local forward_z = look_dz / look_len

        -- Tâm điểm tụ lực cách 3.5 đơn vị phía trước mặt
        local center_x = my_x + forward_x * 3.5
        local center_y = my_y + 0.5 + forward_y * 3.5
        local center_z = my_z + forward_z * 3.5

        local right_side_x = -forward_z
        local right_side_z = forward_x

        local left_x  = center_x - right_side_x * 2.5
        local left_z  = center_z - right_side_z * 2.5
        local right_x = center_x + right_side_x * 2.5
        local right_z = center_z + right_side_z * 2.5

        -- 4. Khóa di chuyển
        print("[Hư Thức Tử] Bước 2: Khóa di chuyển nhân vật.")
        local lockMove = { [1] = "player", [2] = "setActionAttrState", [3] = { myUin, 1, false } }
        pcall(function() ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, lockMove) end)

        -- 5. Triệu hồi Mob Đỏ và Xanh ở 2 bên
        print("[Hư Thức Tử] Bước 3: Triệu hồi Mob Đỏ và Xanh.")
        local spawnRedMob = { [1] = "world", [2] = "spawnMob", [3] = { left_x, center_y, left_z, 3270, 1, true } }
        local spawnBlueMob = { [1] = "world", [2] = "spawnMob", [3] = { right_x, center_y, right_z, 3270, 1, true } }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, spawnRedMob)
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, spawnBlueMob)
        end)

        threadpool:wait(0.2)

        -- 6. Hiệu ứng ban đầu
        CurWorld:playSoundAndParticleEffect(left_x, center_y + 0.5, left_z, 0, 0, 0, 0, left_x, center_y + 0.5, left_z, 'particles/3503_lavaball.ent', 1.2, 40)
        CurWorld:playSoundAndParticleEffect(right_x, center_y + 0.5, right_z, 0, 0, 0, 0, right_x, center_y + 0.5, right_z, 'particles/3504_body.ent', 1.2, 40)

        threadpool:wait(2.0)

        -- 7. Hoạt ảnh gom tụ (Lerp về tâm)
        local mergeSteps = 10
        for step = 1, mergeSteps do
            local ratio = step / mergeSteps
            local cur_left_x  = left_x + (center_x - left_x) * ratio
            local cur_left_z  = left_z + (center_z - left_z) * ratio
            local cur_right_x = right_x + (center_x - right_x) * ratio
            local cur_right_z = right_z + (center_z - right_z) * ratio

            CurWorld:playSoundAndParticleEffect(cur_left_x, center_y + 0.5, cur_left_z, 0, 0, 0, 0, cur_left_x, center_y + 0.5, cur_left_z, 'particles/3503_lavaball.ent', 1.0, 10)
            CurWorld:playSoundAndParticleEffect(cur_right_x, center_y + 0.5, cur_right_z, 0, 0, 0, 0, cur_right_x, center_y + 0.5, cur_right_z, 'particles/3504_body.ent', 1.0, 10)
            threadpool:wait(0.1)
        end

        -- 8. Tạo cầu Tím (Purple) tại tâm
        local chatPurple = { [1] = "chat", [2] = "sendChatMsg", [3] = { myUin, "Hư Thức: TỬ (PURPLE)!" } }
        pcall(function() ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, chatPurple) end)

        local spawnPurpleMob = { [1] = "world", [2] = "spawnMob", [3] = { center_x, center_y, center_z, 3270, 1, true } }
        pcall(function() ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, spawnPurpleMob) end)

        CurWorld:playSoundAndParticleEffect(center_x, center_y + 0.5, center_z, 0, 0, 0, 0, center_x, center_y + 0.5, center_z, 'particles/3504_chaosball.ent', 2.0, 40)

        -- Đợi 1 giây sau khi tụ xong
        threadpool:wait(1.0)

        local real_aim_ok, real_ret, real_aim_x, real_aim_y, real_aim_z = pcall(function()
            return GameVM.Player:getAimPos(myUin)
        end)

        if not real_aim_ok or real_ret ~= 0 or real_aim_x == nil then
            real_aim_x = center_x + forward_x * 20
            real_aim_y = center_y + forward_y * 20
            real_aim_z = center_z + forward_z * 20
        end

        -- Tính toán hướng bay chính xác từ tâm cầu Tím đến vị trí tâm ngắm hiện tại của camera
        local dx = real_aim_x - center_x
        local dy = real_aim_y - center_y
        local dz = real_aim_z - center_z

        local len = math.sqrt(dx * dx + dy * dy + dz * dz)
        if len < 0.000001 then len = 1 end

        local dir_x = dx / len
        local dir_y = dy / len
        local dir_z = dz / len

        -- 10. BẮN ĐẠN 15509 BAY THẲNG VỀ HƯỚNG TÂM NGẮM (Không bị trọng lực kéo lệch nhờ tốc độ cao)
        print("[Hư Thức Tử] Bắn đạn 15509 theo hướng camera mới nhất!")
        local shootProjectile = {
            [1] = "world",
            [2] = "spawnProjectile",
            [3] = {
                myUin,
                15509,  -- ID đạn
                center_x, center_y + 0.5, center_z,  -- Xuất phát từ tâm cầu Tím
                real_aim_x, real_aim_y, real_aim_z,  -- Đích đến chuẩn theo tâm camera lúc bắn
                800                                  -- Tốc độ bay cao để hạn chế tối đa trọng lực
            }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, shootProjectile)
        end)

        -- 11. VÒNG LẶP LASER CÀN QUÉT HÌNH TRỤ 2x2 (Đi theo đúng hướng tâm ngắm)
        print("[Hư Thức Tử] Chạy tia Laser hủy diệt càn quét...")
        local travelSteps = 40  
        local stepLength = 1.0  

        for s = 1, travelSteps do
            center_x = center_x + dir_x * stepLength
            center_y = center_y + dir_y * stepLength
            center_z = center_z + dir_z * stepLength

            -- Quét sạch block hình trụ 2x2 xung quanh đường đi
            local min_bx = math.floor(center_x - 2)
            local min_by = math.floor(center_y - 2)
            local min_bz = math.floor(center_z - 2)
            local max_bx = math.floor(center_x + 2)
            local max_by = math.floor(center_y + 2)
            local max_bz = math.floor(center_z + 2)

            local clearCylinder = {
                [1] = "world",
                [2] = "despawnBlockByBox",
                [3] = { min_bx, min_by, min_bz, max_bx, max_by, max_bz, 0 }
            }
            pcall(function()
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, clearCylinder)
            end)

            -- Hiệu ứng tia Laser bám sát đường đi
            CurWorld:playSoundAndParticleEffect(
                center_x, center_y + 0.5, center_z, 0, 0, 0, 0,
                center_x, center_y + 0.5, center_z,
                'particles/3504_chaosball.ent', 2.0, 40
            )

            threadpool:wait(0.03)
        end

        -- 12. NỔ HỦY DIỆT TẠI ĐÍCH ĐẾN
        local end_min_bx = math.floor(center_x - 3)
        local end_min_by = math.floor(center_y - 3)
        local end_min_bz = math.floor(center_z - 3)
        local end_max_bx = math.floor(center_x + 3)
        local end_max_by = math.floor(center_y + 3)
        local end_max_bz = math.floor(center_z + 3)

        local explosionBox = {
            [1] = "world",
            [2] = "despawnBlockByBox",
            [3] = { end_min_bx, end_min_by, end_min_bz, end_max_bx, end_max_by, end_max_bz, 0 }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, explosionBox)
        end)

        for i = 1, 3 do
            CurWorld:playSoundAndParticleEffect(
                center_x, center_y + 0.5, center_z, 0, 0, 0, 0,
                center_x, center_y + 0.5, center_z,
                'particles/3504_chaosball.ent', 3.0, 60
            )
            threadpool:wait(0.2)
        end

        -- 13. Dọn dẹp Mob và mở khóa di chuyển cho nhân vật
        local cleanMobs = {
            [1] = "world",
            [2] = "despawnMobByBox",
            [3] = { center_x - 15, center_y - 10, center_z - 15, center_x + 15, center_y + 10, center_z + 15, 3270 }
        }
        pcall(function() ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, cleanMobs) end)

        local unlockMove = { [1] = "player", [2] = "setActionAttrState", [3] = { myUin, 1, true } }
        pcall(function() ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, unlockMove) end)

        ShowGameTipsWithoutFilter("#c00ff00[Hư Thức Tử] Khai")
        print("[Hư Thức Tử] --- HOÀN TẤT THỰC THI CHIÊU THỨC ---")
    end)
end

-- Gọi thực thi hàm
huThucTuClean()
