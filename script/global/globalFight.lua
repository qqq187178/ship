-- 增加新类型部队的时候，统一到这里添加
-- 一下方法只是把以后新加集中到这里了，有时间优化可以把以前的逻辑都合并过来
-- 新增一种战斗部队的时候需要修改下面方法和所有  airShipId

-- 在请求之前添加各种类型的部队（新加的放到这里)
function GF_reqAddTroops(troopsTb, battleType)
    if warAirShipVoApi:checkSysOpen(false) == true then
        troopsTb.airship = warAirShipTroopsVoApi:getTempAirShipId(battleType)
    end
    if mechaVoApi:checkOpen() == true then
        troopsTb.mecha = mechaTroopsVoApi:getTempMechaId(battleType)
    end
	return troopsTb
end

-- 添加新类型战斗的时候用
function GF_showSetTankDialog(layerNum, troopsType, ptb)
    local td = commonnSetTankDialog:new(troopsType, ptb)
    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("ac_hglx_lb3"),true,layerNum + 1)
    sceneGame:addChild(dialog,layerNum)
end

-- 保存临时部队
function GF_saveTemTroops(battleType)
    if warAirShipVoApi:checkSysOpen(false) == true then
        -- 飞艇
        local temId=warAirShipTroopsVoApi:getTempAirShipId(battleType)
        warAirShipTroopsVoApi:setAirShipId(battleType, temId)
        local oldId=warAirShipTroopsVoApi:getAirShipId(battleType)
        print("保存临时部队...飞艇", battleType, temId, oldId)
    end
    if mechaVoApi:checkOpen() == true then
        -- 机甲
        local temId=mechaTroopsVoApi:getTempMechaId(battleType)
        mechaTroopsVoApi:setMechaId(battleType, temId)
        local oldId=mechaTroopsVoApi:getMechaId(battleType)
        print("保存临时部队...机甲", battleType, temId, oldId)
    end
end

-- 把保存部队设置到临时部队
function GF_troopsSaveToTemp(battleType)
    if warAirShipVoApi:checkSysOpen(false) == true then
        -- 飞艇
        local oldId=warAirShipTroopsVoApi:getAirShipId(battleType)
        warAirShipTroopsVoApi:setTempAirShipId(battleType, oldId)
        print("把保存部队设置到临时部队...飞艇", battleType, oldId)
    end
    if mechaVoApi:checkOpen() == true then
        -- 机甲
        local oldId=mechaTroopsVoApi:getMechaId(battleType)
        mechaTroopsVoApi:setTempMechaId(battleType, oldId)
        print("把保存部队设置到临时部队...机甲", battleType, oldId)
    end
end

-- 把type1的阵型复制到type2
function GF_troopsAToB(battleType1, battleType2)
    if warAirShipVoApi:checkSysOpen(false) == true then
        -- 飞艇
        local oldId=warAirShipTroopsVoApi:getAirShipId(battleType1)
        warAirShipTroopsVoApi:setAirShipId(battleType2, oldId)
    end

    if mechaVoApi:checkOpen() == true then
        -- 机甲
        local oldId=mechaTroopsVoApi:getMechaId(battleType1)
        mechaTroopsVoApi:setMechaId(battleType2, oldId)
    end
end

-- 检测部队是一样 如果一样返回true 否则返回false  不要看方法名含义，后来改了，
function GF_isChangeTroops(battleType)
    -- 超级装备
    local tmpEmblemID = superEquipVoApi:getTmpEquip(battleType)
    local emblemID = superEquipVoApi:getBattleEquip(battleType)
    local isSameEmblem = tmpEmblemID==emblemID

    -- 飞机
    local tmpPlaneID = planeVoApi:getTmpEquip(battleType)
    local planeID = planeVoApi:getBattleEquip(battleType)
    local isSamePlane=tmpPlaneID==planeID

    -- 红色超级装备
    local tmpEquipSkill = redEquipVoApi:getTmpEquipSkill(battleType)
    local equipSkillSkill = redEquipVoApi:getBattleEquipSkill(battleType)
    local isSameEquipSkill = tmpEquipSkill==equipSkillSkill

    -- AI部队
    local isAiSame=AITroopsFleetVoApi:isSameAI(battleType)

    -- 飞艇
    local temId=warAirShipTroopsVoApi:getTempAirShipId(battleType)
    local oldId=warAirShipTroopsVoApi:getAirShipId(battleType)
    local isSameAirShip=temId==oldId
    if warAirShipVoApi:checkSysOpen(false) == false then
        isSameAirShip = true
    end

    -- 机甲
    local tmpMechaId=mechaTroopsVoApi:getTempMechaId(battleType)
    local oldMechaId=mechaTroopsVoApi:getMechaId(battleType)
    local isSameMecha=tmpMechaId==oldMechaId
    if mechaVoApi:checkOpen() == false then
        isSameMecha = true
    end

    local isSameOther=isSameEmblem and isSamePlane and isSameEquipSkill and isAiSame and isSameAirShip and isSameMecha

    print("xxxxxxxx", battleType, isSameEmblem, isSamePlane, isSameEquipSkill, isAiSame, isSameAirShip, isSameMecha)
    return isSameOther
end

-- 设置某个类型的部队
function GF_setTroops(battleType, data, isMore)
    if data==nil then
        do return end
    end
    if data.airship and warAirShipVoApi:checkSysOpen(false) == true then
        if isMore==true then
            for k,v in pairs(data.airship) do
                if v ~= 0 then
                    warAirShipTroopsVoApi:setAirShipId(battleType+tonumber(k), v)
                end
            end
        else
            warAirShipTroopsVoApi:setAirShipId(battleType, data.airship)
        end
    else
        warAirShipTroopsVoApi:setAirShipId(battleType, nil)
    end

    if data.mecha and mechaVoApi:checkOpen() == true then
        if isMore==true then
            for k,v in pairs(data.mecha) do
                if v ~= 0 then
                    mechaTroopsVoApi:setMechaId(battleType+tonumber(k), v)
                end
            end
        else
            mechaTroopsVoApi:setMechaId(battleType, data.mecha)
        end
    else
        mechaTroopsVoApi:setMechaId(battleType, nil)
    end
end

function GF_refreshTroops(type,layer,layerNum,isShowTank,tankTb,heroTb,equipId,planePos,sequipSkill,aitroops)
    local airShipId=warAirShipTroopsVoApi:getAirShipId(type)
    local mechaId=mechaTroopsVoApi:getMechaId(type)
    G_updateSelectTankLayer(type,layer,layerNum,isShowTank,tankTb,heroTb,equipId,planePos,sequipSkill,aitroops,airShipId,mechaId)
end


