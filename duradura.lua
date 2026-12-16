-- ==========================================================
-- TÍNH NĂNG: TRIỆU HỒI MAHORAGA LÊN HOST PHÒNG (KÈM KẾT LIỄU)
-- ==========================================================
function triuHoiMahoraga()
    threadpool:work(function()
        -- 1. Kiểm tra xem người chơi đã vào phòng game chưa
        if not ClientCurGame or not ClientCurGame:isInGame() then
            ShowGameTipsWithoutFilter("#cFF7aadHãy vào phòng trước")
            return
        end

        -- Lấy UIN của Host phòng (Chủ phòng)
        local hostUin = ClientCurGame:getHostUin()
        if not hostUin or hostUin <= 1000 then
            ShowGameTipsWithoutFilter("#cff0000Không xác định được Host của phòng")
            return
        end

        local myUin = AccountManager:getUin()
        if not myUin then
            ShowGameTipsWithoutFilter("#cff0000Không lấy được UIN người chơi")
            return
        end

        ShowGameTipsWithoutFilter("#cFFAAFF[Mahoraga] Tìm thấy Host (UIN: " .. tostring(hostUin) .. "), bắt đầu nghi thức...")

        -- 2. Khóa di chuyển của Host ngay lập tức
        local lockMove = {
            [1] = "player",
            [2] = "setActionAttrState",
            [3] = { hostUin, 1, false } -- false = cấm di chuyển
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, lockMove)
        end)

        -- 3. Lấy vị trí của bạn để kéo Host về phía sau bạn
        local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
        local base_x, base_y, base_z = x / 100, y / 100, z / 100
        
        local spawn_x = base_x
        local spawn_y = base_y
        local spawn_z = base_z - 3 

        local tdataTele = {
            [1] = "player",
            [2] = "setPosition",
            [3] = { hostUin, spawn_x, spawn_y, spawn_z }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataTele)
        end)

        -- 4. Chỉnh kích thước của Host thành 2.4
        local tdataScale = {
            [1] = "player",
            [2] = "setAtt",
            [3] = { hostUin, 2.4, 21 }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataScale)
        end)

        -- 5. Đổi tên Host thành #b#W MAHORAGA
        local tdataName = {
            [1] = "actor",
            [2] = "setnickname",
            [3] = { hostUin, "#b#W MAHORAGA" }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataName)
        end)

        -- 6. Đổi skin của Host thành ID: 384
        local tdataSkin = {
            [1] = "actor",
            [2] = "changeCustomModel",
            [3] = { hostUin, "skin_384" }
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataSkin)
        end)

        -- 7. Chỉnh máu Host thành 10.000.000 và sát thương thành 2000
        local tdataHp1 = { [1] = "player", [2] = "setAtt", [3] = { hostUin, 10000000, 1 } }
        local tdataHp2 = { [1] = "player", [2] = "setAtt", [3] = { hostUin, 10000000, 2 } }
        local tdataAtk = { [1] = "player", [2] = "setAtt", [3] = { hostUin, 2000, 17 } }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataHp1)
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataHp2)
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataAtk)
        end)

        -- 8. Phát hiệu ứng lặp lại 3 lần, mỗi giai đoạn kéo dài 2.0 giây và dịch chuyển tiến dần lên
        local domainEffects = { "mob_3510_death", "mob_3511_chusheng", "teleport_transfer" }
        
        for step = 1, 3 do
            local current_spawn_z = spawn_z + (step * 0.4)
            local tdataMoveUp = {
                [1] = "player",
                [2] = "setPosition",
                [3] = { hostUin, spawn_x, spawn_y, current_spawn_z }
            }
            pcall(function()
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataMoveUp)
            end)

            for _, effName in ipairs(domainEffects) do
                local tdataEff = {
                    [1] = "actor",
                    [2] = "playBodyEffectByFile",
                    [3] = { hostUin, effName, true }
                }
                pcall(function()
                    ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdataEff)
                end)
            end

            ShowGameTipsWithoutFilter("#cFFAA00[Mahoraga] Đang triệu hồi Host... Giai đoạn " .. step .. "/3 (2s)")
            
            -- Mỗi giai đoạn chờ đúng 2 giây
            threadpool:wait(2.0)
        end

        -- 9. Mở lại quyền di chuyển cho Host
        local unlockMove = {
            [1] = "player",
            [2] = "setActionAttrState",
            [3] = { hostUin, 1, true } -- true = cho phép di chuyển trở lại
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, unlockMove)
        end)

        threadpool:wait(0.5)

        -- 10. Để Host (Mahoraga) ra đòn tiêu diệt (kill) bạn ngay lập tức
        local killYou = {
            [1] = "actor",
            [2] = "playerHurt",
            [3] = { hostUin, myUin, 1.8e+308, 0 } -- Host đánh bạn với sát thương vô hạn
        }
        pcall(function()
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, killYou)
        end)

        ShowGameTipsWithoutFilter("#cFF0000[Mahoraga] Thức thần Mahoraga (Host) đã ra đòn kết liễu bạn!")
    end)
end
triuHoiMahoraga()
