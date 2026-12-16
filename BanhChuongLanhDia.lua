function BanhTruongLanhDia()
    local blockDome = 138     -- Khối mái vòm và sàn
    local blockLight = 550    -- Khối thắp sáng tâm và vòng tròn r12
    local R = 25              -- Bán kính lãnh địa
    local lockTime = 45       -- Thời gian duy trì lãnh địa (45 giây)

    -- Bộ 3 ID hiệu ứng độc quyền
    local domainEffects = { "mob_3510_death", "mob_3511_chusheng", "teleport_transfer" }

    -- Lấy vị trí người chơi và hạ sàn thấp xuống 1 block
    local px, py, pz = CurMainPlayer:getPosition(0, 0, 0)
    local cx = math.floor(px / 100)
    local cy = math.floor(py / 100) - 1
    local cz = math.floor(pz / 100)
    local myUin = (AccountManager and AccountManager.getUin) and AccountManager:getUin() or 0

    threadpool:work(function()
        ShowGameTipsWithoutFilter("#R[BÀNH TRƯỚNG LÃNH ĐỊA] #cFFD700Khởi tạo không gian phong ấn!")

        -- 1. BẬT BỘ ĐẾM THỜI GIAN TRÊN ĐỈNH MÀN HÌNH (minitimer2)
        pcall(function()
            local t1 = { [1] = "minitimer2", [2] = "createTimer", [3] = { "" } }
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, t1)

            local t2 = { [1] = "minitimer2", [2] = "startBackwardTimer", [3] = { 1, lockTime, false } }
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, t2)

            local t3 = { [1] = "minitimer2", [2] = "showTimerTips", [3] = { {0}, 1, [=[#RLãnh địa kết thúc sau:#B ]=], true } }
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, t3)
        end)

        -- 2. BẬT BỘ 3 HIỆU ỨNG ĐỘC QUYỀN (1480, 1486, 1566)
        for i = 1, #domainEffects do
            local tEff = {
                [1] = "actor",
                [2] = "playBodyEffectByFile",
                [3] = { myUin, domainEffects[i], true }
            }
            pcall(function()
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tEff)
            end)
        end

        -- 3. KHÓA DI CHUYỂN TẤT CẢ NGƯỜI CHƠI TRONG PHÒNG
        local lockedPlayers = {}
        if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
            local num = ClientCurGame:getNumPlayerBriefInfo() or 0
            for i = 1, num do
                local info = ClientCurGame:getPlayerBriefInfo(i - 1)
                if info and info.uin and info.uin > 1000 and info.uin ~= myUin then
                    table.insert(lockedPlayers, info.uin)
                    -- Khóa di chuyển
                    pcall(function()
                        local tLock1 = { [1] = "player", [2] = "setActionAttrState", [3] = { info.uin, 1, false } }
                        ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tLock1)
                    end)
                    pcall(function()
                        local tLock2 = { [1] = "actor", [2] = "setActionAttrState", [3] = { info.uin, 1, false } }
                        ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tLock2)
                    end)
                end
            end
        end

        -- 4. XÂY MÁI VÒM & LƯU TỌA ĐỘ TỪNG KHỐI
        local placedBlocks = {}
        local count = 0

        -- Xây mặt sàn đáy (dy = 0)
        for dx = -R, R do
            for dz = -R, R do
                local distXZSq = dx * dx + dz * dz
                if distXZSq <= (R * R) then
                    local bx = cx + dx
                    local by = cy
                    local bz = cz + dz

                    local currentId = blockDome
                    if dx == 0 and dz == 0 then
                        currentId = blockLight -- Tâm đặt khối 550
                    elseif distXZSq >= (11.3 * 11.3) and distXZSq <= (12.7 * 12.7) then
                        currentId = blockLight -- Vòng tròn r12 thắp sáng bằng khối 550
                    end

                    local tdata = {
                        [1] = "block",
                        [2] = "placeBlock",
                        [3] = { currentId, bx, by, bz, 0, -1 }
                    }
                    ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdata)
                    table.insert(placedBlocks, { bx, by, bz })

                    count = count + 1
                    if count % 35 == 0 then
                        threadpool:wait(0.002)
                    end
                end
            end
        end

        -- Xây vỏ vòm cong bên trên (dy từ 1 đến R)
        for dy = 1, R do
            for dx = -R, R do
                for dz = -R, R do
                    local dist3DSq = dx * dx + dy * dy + dz * dz
                    if dist3DSq <= (R * R) and dist3DSq >= ((R - 1.25) * (R - 1.25)) then
                        local bx = cx + dx
                        local by = cy + dy
                        local bz = cz + dz

                        local tdata = {
                            [1] = "block",
                            [2] = "placeBlock",
                            [3] = { blockDome, bx, by, bz, 0, -1 }
                        }
                        ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tdata)
                        table.insert(placedBlocks, { bx, by, bz })

                        count = count + 1
                        if count % 35 == 0 then
                            threadpool:wait(0.002)
                        end
                    end
                end
            end
        end

        ShowGameTipsWithoutFilter("#c00ff00Lãnh địa hoàn tất! Đã giam cầm " .. #lockedPlayers .. " người chơi (" .. lockTime .. "s).")

        -- 5. CHỜ HẾT THỜI GIAN ĐẾM NGƯỢC (45 GIÂY)
        threadpool:wait(lockTime)

        -- 6. GIẢI TRỪ LÃNH ĐỊA: MỞ HOÀN TOÀN QUYỀN DI CHUYỂN
        ShowGameTipsWithoutFilter("#cFF0000[LÃNH ĐỊA GIẢI TRỪ] #cFFFFFFĐang dọn sạch công trình và khôi phục di chuyển...")

        -- Thu thập toàn bộ người chơi cần mở quyền di chuyển (kể cả người mới vào phòng)
        local restoreUins = {}
        for _, u in ipairs(lockedPlayers) do
            restoreUins[u] = true
        end
        if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
            local num = ClientCurGame:getNumPlayerBriefInfo() or 0
            for i = 1, num do
                local info = ClientCurGame:getPlayerBriefInfo(i - 1)
                if info and info.uin and info.uin > 1000 and info.uin ~= myUin then
                    restoreUins[info.uin] = true
                end
            end
        end

        -- Mở khóa toàn diện (cả cờ di chuyển 1 và toàn bộ cờ hành động)
        local allFlags = { 1, 2, 4, 8, 16, 32, 256, 512, 2048 }
        for targetUin, _ in pairs(restoreUins) do
            pcall(function()
                local tUnlock1 = { [1] = "player", [2] = "setActionAttrState", [3] = { targetUin, 1, true } }
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tUnlock1)
            end)
            pcall(function()
                local tUnlock2 = { [1] = "actor", [2] = "setActionAttrState", [3] = { targetUin, 1, true } }
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tUnlock2)
            end)
            for _, flag in ipairs(allFlags) do
                pcall(function()
                    local tF = { [1] = "player", [2] = "setActionAttrState", [3] = { targetUin, flag, true } }
                    ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tF)
                end)
            end
        end

        -- 7. TẮT BỘ 3 HIỆU ỨNG ĐỘC QUYỀN (1480, 1486, 1566)
        for i = 1, #domainEffects do
            local tStopEff = {
                [1] = "actor",
                [2] = "stopBodyEffectByFile",
                [3] = { myUin, domainEffects[i] }
            }
            pcall(function()
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tStopEff)
            end)
        end

        -- 8. XÓA BỘ ĐẾM THỜI GIAN KHỎI MÀN HÌNH (minitimer2:showTimerTips = false)
        pcall(function()
            local tHideTimer = {
                [1] = "minitimer2",
                [2] = "showTimerTips",
                [3] = { {0}, 1, "", false }
            }
            ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tHideTimer)
        end)

        -- 9. XÓA TOÀN BỘ CÔNG TRÌNH BẰNG DESTROYBLOCK (KHÔNG RƠI VẬT PHẨM)
        local removeCount = 0
        for _, pos in ipairs(placedBlocks) do
            local tDestroy = {
                [1] = "block",
                [2] = "destroyBlock",
                [3] = { pos[1], pos[2], pos[3], false }
            }
            pcall(function()
                ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_BordCast, tDestroy)
            end)

            removeCount = removeCount + 1
            if removeCount % 50 == 0 then
                threadpool:wait(0.002)
            end
        end

        ShowGameTipsWithoutFilter("#c00ff00Lãnh địa đã tan biến hoàn toàn! Mọi người chơi đã được tự do di chuyển.")
    end)
end

-- Kích hoạt Bành Trướng Lãnh Địa
BanhTruongLanhDia()
