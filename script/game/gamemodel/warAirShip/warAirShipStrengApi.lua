-- 战争飞艇
warAirShipStrengApi={}

-- 获取飞艇信息
function warAirShipStrengApi:getInfoById(sid)
    -- local composeFid=cfg.composeFid --合成需要飞艇碎片id
    -- local maxQuality=cfg.maxQuality --飞艇最高品质
    -- local fragNums=cfg.fragNums --解锁飞艇需要碎片数量
    -- local airShipType=cfg.airShipType --飞艇类型 (1=内政型（不可参战），2=战斗型）
    -- local buffType=cfg.buffType --内政效果类型（对应hxbuff配置中的bid）
    -- local value=cfg.value --内政效果基础参数
    -- local bindSid=cfg.bindSid --固有技能id
    -- local tech=cfg.tech --科技树id
    -- local baseStrength=cfg.baseStrength --强度基数
    -- local baseSpace=cfg.baseSpace --初始武器空间（id表示对应格子id）
    -- local sNumLimit=cfg.sNumLimit --可装备技能数

    local obj={}
    obj.sid=sid
    obj.cfg=airshipCfg.airshipList[sid]
    obj.buffName=getlocal("buff_name_"..obj.cfg.buffType, {obj.cfg.value})
    obj.airShipName=getlocal("warAirShip_airShip_name_"..sid)

    local info=warAirShipVoApi:getInfoByShipId(sid)
    obj.noHas=info.noHas
    obj.quality=info.quality
    obj.skillLv=info.tfLv
    obj.skillIcon=self:getHxIconPic(obj.cfg.bindSid)

    local gCfg=airshipCfg.reform[sid]
    local nextQuality=math.min(#gCfg, obj.quality+1)
    obj.gzCfg=gCfg[nextQuality]
    obj.gzDesc=""
    -- local nameTb={a2=0, a3=1, a4=2, a5=4, a6=8}
    local shipType = gCfg[2].shipType
    if shipType then
        obj.gzDesc=getlocal("warAirShip_gz_name", {getlocal("ship_name"..shipType), obj.gzCfg.buffValue*100})
    end
    obj.gzUnlock=obj.gzCfg.unlockTech
    obj.gzNeedItem=FormatItem(obj.gzCfg.need)[1]

    obj.techTreeCfg=airshipCfg.tech[obj.cfg.tech]
    obj.treeRowPoint=airshipCfg.treeRowPoint
    obj.treeCellH=airshipCfg.treePx
    obj.treeLieNum=#obj.treeRowPoint
    local findTid=0
    for k,v in pairs(obj.techTreeCfg) do
        findTid=math.max(findTid, tonumber(RemoveFirstChar(k)))
    end
    obj.treeTotalH=math.ceil(obj.techTreeCfg["t"..findTid].treeCell/5)*obj.treeCellH+obj.treeCellH+100

    obj.qdNum=self:getQD(obj) -- 获取飞艇强度

    return obj
end

-- 科技是否解锁
function warAirShipStrengApi:techIsUnLock(sid, quality, techCfg)
    if techCfg.preTid==nil then
        return true
    elseif warAirShipStrengApi:getTechLv(sid, techCfg.tid) then
        return true
    elseif techCfg.reformLv and quality<techCfg.reformLv[2] then
        return false
    elseif techCfg.buildingLv and warAirShipVoApi:getBuildLv()<techCfg.buildingLv then
        return false
    else
        for k,v in pairs(techCfg.preTid) do
            local techLv=warAirShipStrengApi:getTechLv(sid, v)
            local preCfg=airshipCfg.tech[techCfg.tech][v]
            if techLv==nil or techLv<techCfg.preTidLv[k] then
                return false
            end
        end
        return true
    end
end

-- 获取飞艇强度
function warAirShipStrengApi:getQD(info)
    local techTreeCfg=info.techTreeCfg
    local techInfo=warAirShipVoApi:getInfoByShipId(info.sid)
    local techLvTb=techInfo.techLvTb
    local skillTb=techInfo.skillTb

    --科技强度=已激活科技的techStrengthC*对应科技等级
    local techNum=0
    local idx=0
    for k,v in pairs(techTreeCfg) do
        local lv=techLvTb[v.tid] or 0
        techNum=techNum+v.techStrengthC*lv
    end

    -- 改造强度=飞艇改造品质quality对应的asStrengthC
    local gzNum=warAirShipVoApi:getCfg("reform")[info.sid][info.quality].asStrengthC or 0

    -- 飞艇技能总强度=固有技能强度+装配在飞艇上的技能强度
    -- 单个技能强度=技能等级lv对应的skillStrengthC
    local skillNum=info.cfg.baseStrength 
    local skillBag=techInfo.dragTb
    for k,v in pairs(skillBag) do
        if v then
            local weaponLv = warAirShipVoApi:getWeaponsLvById(k)
            skillNum=skillNum + self:getWeaponStrength(k)
        end
    end

    -- 天赋强度
    local talentNum = 0
    local talentId = info.cfg.bindSid
    if talentId then
        local talentLv = math.max(info.skillLv, 1)
        talentNum = self:getTalentStrength(talentId, talentLv)
    end

    -- 单个飞艇强度（前端）=科技强度+改造强度+飞艇武器总强度+天赋强度
    local totalNum=techNum+gzNum+skillNum+talentNum
    -- print("总强度....totalNum, techNum, gzNum, skillNum, talentNum..", totalNum, techNum, gzNum, skillNum, talentNum)
    return totalNum
end

-- 获取某飞艇对应等级天赋的强度
function warAirShipStrengApi:getTalentStrength(talentID,talentLv)
    local strengthValue = 0
    if talentID and talentLv > 0 then
        strengthValue = warAirShipVoApi:getCfg("talent")[talentID]["skillStrengthC"][talentLv] or 0
    end
    return strengthValue
end

-- 获取某个飞艇武器的强度值
function warAirShipStrengApi:getWeaponStrength(weaponID)
    local strengthValue = 0
    if weaponID then
        local weaponLv = warAirShipVoApi:getWeaponsLvById(weaponID)
        strengthValue = warAirShipVoApi:getCfg("skill")[weaponID].skillStrengthC[weaponLv]
    end
    return strengthValue
end

-- 获取科技树配置
function warAirShipStrengApi:getTechCfg(tid)
    local techCfg=nil
    for k,v in pairs(airshipCfg.tech) do
        for m,n in pairs(v) do
            if n.tid==tid then
                return n
            end
        end
    end
    return techCfg
end

-- 获取科技树某个科技等级
function warAirShipStrengApi:getTechLv(sid, tid)
    local techLvTb=warAirShipVoApi:getInfoByShipId(sid).techLvTb
    return techLvTb[tid]
end

-- 根据科技树格子id获取对应的x，y
function warAirShipStrengApi:getTreeCellPos(cellId, info)
    local cellH=info.treeTotalH
    local lieNum=info.treeLieNum
    local treeCellH=info.treeCellH
    local treeRowPoint=info.treeRowPoint

    local lNum=cellId%lieNum
    if lNum==0 then
        lNum=5
    end
    local hNum=math.ceil(cellId/lieNum)
    local sx=treeRowPoint[lNum]
    local sy=cellH-hNum*treeCellH+treeCellH*0.5
    return sx, sy
end

function warAirShipStrengApi:getTFMaxLv_addNum(sid)
    local treeCfg=airshipCfg.tech[ airshipCfg.airshipList[sid].tech ]
    local techLvTb=warAirShipVoApi:getInfoByShipId(sid).techLvTb
    local addLv=0
    for k,v in pairs(treeCfg) do
        local techLv=techLvTb[v.tid] or 0
        if techLv>0 then
            if v.techEffectType==3 then
                if v.spEffect[1]==4 then
                    addLv=addLv+v.spEffect[2]*techLv
                end
            end
        end
    end
    return addLv
end

-- 1=特殊效果类型（1=解锁技能格子，2=我方xx类型战舰受到真实伤害效果降低x%），
-- 参数2=每级提升特殊效果参数（表示解锁格子id或特殊效果参数），
-- 参数3=生效战舰类型（1=战列舰，2=潜艇，4=护卫舰，8=航母，0=全体战舰），
-- 参数4=作用对象（1=我方，2=敌方）
function warAirShipStrengApi:getTechSXTb(treeCfg, sid)
    local techLvTb=warAirShipVoApi:getInfoByShipId(sid).techLvTb
    local techType=0 --techType=科技类型 1=普通科技，2=核心科技
    local defStrTb={}
    local sxStrTb={} --属性用来做特殊展示， 属性文字一排两条，其他的一行一条
    local sxKeyTb = {} -- 属性的key
    for k,v in pairs(treeCfg) do
        techType=v.techEffectType
        local techLv=techLvTb[v.tid] or 0
        if techLv>0 then
            if techType==1 then
                local descKey="buff_name_"..v.bEffect[1]
                local value=v.bEffect[2]*techLv
                if v.bEffect[2] < 1 then
                    value = v.bEffect[2]*techLv*100
                end
                if defStrTb[descKey]==nil then
                    defStrTb[descKey]={value}
                else
                    defStrTb[descKey][1]=defStrTb[descKey][1]+value
                end
            elseif techType==2 then
                local descStr=getlocal("ship_name"..v.attr[3])..getlocal("property_"..v.attr[1])
                if G_isLongLanguage()==true then
                    descStr=getlocal("ship_name"..v.attr[3]).." "..getlocal("property_"..v.attr[1])
                end
                local value=v.attr[2]*techLv
                sxStrTb[descStr]=(sxStrTb[descStr] or 0)+value
                sxKeyTb[descStr]=v.attr[1]
            elseif techType==3 then
                -- 1=解锁技能格子，2=我方xx类型战舰受到真实伤害效果降低x%）
                if v.spEffect[1]==1 then
                    -- local str=""
                    -- for m,n in pairs(v.spEffect[2]) do
                    --     str=str..n..(k==#v.spEffect[2] and "" or ",")
                    -- end
                    -- descKey="warAirShip_streng_tech_unlockTeck"
                    -- descValueTb={str}
                elseif v.spEffect[1]==2 then
                    -- 参数4=作用对象（1=我方，2=敌方）
                    local str1=v.spEffect[4]==1 and getlocal("warAirShip_streng_tech_ower") or getlocal("warAirShip_streng_tech_enemy")
                    -- 参数3=生效战舰类型（1=战列舰，2=潜艇，4=护卫舰，8=航母，0=全体战舰），
                    local str2=getlocal("ship_name"..v.spEffect[3])
                    -- 参数2=每级提升特殊效果参数（表示解锁格子id或特殊效果参数），

                    local descKey="warAirShip_streng_tech_desc"
                    local value=v.spEffect[2]*techLv
                    if v.spEffect[2] < 1 then
                        value=v.spEffect[2]*techLv*100
                    end
                    if defStrTb[descKey]==nil then
                        defStrTb[descKey]={str1, str2, value}
                    else
                        defStrTb[descKey][3]=defStrTb[descKey][3]+value
                    end
                elseif v.spEffect[1]==3 then
                    local descKey="warAirShip_streng_tech_skill_type3"
                    local value=v.spEffect[2]*techLv*100
                    if defStrTb[descKey]==nil then
                        defStrTb[descKey]={value}
                    else
                        defStrTb[descKey][1]=defStrTb[descKey][1]+value
                    end
                elseif v.spEffect[1]==4 then
                    local descKey="warAirShip_streng_tech_skill_type4"
                    local value=v.spEffect[2]*techLv
                    if defStrTb[descKey]==nil then
                        defStrTb[descKey]={value}
                    else
                        defStrTb[descKey][1]=defStrTb[descKey][1]+value
                    end
                elseif v.spEffect[1]==5 then
                    local value=v.spEffect[2]*techLv*100
                    local name1=getlocal("ship_name"..v.spEffect[4])
                    local name2=getlocal("ship_name"..v.spEffect[3])
                    local descKey="warAirShip_streng_tech_skill_type5"..name1..name2
                    if defStrTb[descKey]==nil then
                        defStrTb[descKey]={value, name1, name2}
                    else
                        defStrTb[descKey][1]=defStrTb[descKey][1]+value
                    end
                end
            end
        end
    end

    local midTb={}
    local defStrTb2={}
    for k,v in pairs(defStrTb) do
        if string.find(k, "warAirShip_streng_tech_skill_type5") then
            table.insert(midTb, getlocal("warAirShip_streng_tech_skill_type5", v))
        else
            table.insert(defStrTb2, getlocal(k, v))
        end
    end

    for k,v in pairs(midTb) do
        table.insert(defStrTb2, v)
    end

    local sxStrTb2={}
    local sxStrTb3={} -- {{name:"属性名字", value:"属性值"}, {name:"属性名字", value:"属性值"}, {name:"属性名字", value:"属性值"}}
    for k,v in pairs(sxStrTb) do
        local attNum=v
        local attType=sxKeyTb[k]
        local multNum = 1 
        if attType then
            multNum = G_getPropertyMultipleValue(attType)
        end
        if multNum>1 then
            attNum=(attNum*100).."%"
        end
        local sortIndex = 100
        if attType then
            if warAirShipVoApi:getCfg("attrIndex")[attType] then
                sortIndex = warAirShipVoApi:getCfg("attrIndex")[attType]
            end
        end

        table.insert(sxStrTb2, {str=getlocal(k).." : "..attNum, index=sortIndex})
        table.insert(sxStrTb3, {name=getlocal(k), value="+"..attNum, index=sortIndex, sxKey=sxKeyTb[k]})
    end

    local function sortFun(a, b)
        return a.index < b.index
    end
    table.sort(sxStrTb2,sortFun)
    table.sort(sxStrTb3,sortFun)

    local totalH=G_getLS(32, 64)*#defStrTb2+16*#sxStrTb2+32
    return sxStrTb2,defStrTb2,totalH, sxStrTb3
end

function warAirShipStrengApi:getTechSX(tid, sid)
    local buffDesc="" 
    local addStr=nil
    local techCfg=self:getTechCfg(tid)
    local techType=techCfg.techEffectType --techType=科技类型 1=普通科技，2=核心科技
    local techLv=self:getTechLv(sid, techCfg.tid) or 0
    local totalAddValueStr=nil
    
    if techType==1 then
        local attValue=techCfg.bEffect[2]
        totalAddValueStr = attValue * techLv
        addStr=attValue
        if attValue<1 then
            addStr=(attValue*100).."%"
            totalAddValueStr = (attValue * techLv * 100).."%"
        end

        buffDesc=getlocal("buff_name_"..techCfg.bEffect[1], {attValue<1 and (attValue*100) or (attValue)})
    elseif techType==2 then
        local attNum=techCfg.attr[2]
        local attType=techCfg.attr[1]
        local multNum = G_getPropertyMultipleValue(attType)
        if multNum > 1 then
            addStr=(attNum*multNum).."%"
            attNum=(attNum*multNum)*techLv.."%"
        else
            addStr=attNum
            attNum=attNum*techLv
        end
        local descStr=getlocal("ship_name"..techCfg.attr[3])..getlocal("property_"..techCfg.attr[1])
        if G_isLongLanguage()==true then
            descStr=getlocal("ship_name"..techCfg.attr[3]).." "..getlocal("property_"..techCfg.attr[1])
        end
        buffDesc=descStr.." +"..addStr
        totalAddValueStr = attNum
    elseif techType==3 then
        -- 1=解锁技能格子，2=我方xx类型战舰受到真实伤害效果降低x%）
        if techCfg.spEffect[1]==1 then
            local str=""
            for k,v in pairs(techCfg.spEffect[2]) do
                str=str..v..(k==#techCfg.spEffect[2] and "" or ",")
            end
            buffDesc=getlocal("warAirShip_streng_tech_unlockTeck", {str})
        elseif techCfg.spEffect[1]==2 then
            -- 参数4=作用对象（1=我方，2=敌方）
            local str1=techCfg.spEffect[4]==1 and getlocal("warAirShip_streng_tech_ower") or getlocal("warAirShip_streng_tech_enemy")
            -- 参数3=生效战舰类型（1=战列舰，2=潜艇，4=护卫舰，8=航母，0=全体战舰），
            local str2=getlocal("ship_name"..techCfg.spEffect[3])
            -- 参数2=每级提升特殊效果参数（表示解锁格子id或特殊效果参数），

            local value=techCfg.spEffect[2]
            if value < 1 then
                value = value * 100
            end
            addStr=value.."%"
            buffDesc=getlocal("warAirShip_streng_tech_desc", {str1, str2, value})

            totalAddValueStr = (value*techLv).."%"
        elseif techCfg.spEffect[1]==3 then
            local value=techCfg.spEffect[2]*100
            addStr=value.."%"
            buffDesc=getlocal("warAirShip_streng_tech_skill_type3", {value})
            totalAddValueStr = (value*techLv).."%"
        elseif techCfg.spEffect[1]==4 then
            local value=techCfg.spEffect[2]
            addStr=value
            buffDesc=getlocal("warAirShip_streng_tech_skill_type4", {value})
            totalAddValueStr = value*techLv
        elseif techCfg.spEffect[1]==5 then
            buffDesc=getlocal("warAirShip_tech_des_"..techCfg.tid, {techCfg.spEffect[2]*100})
            if string.find(buffDesc, "{1}") then
                local startIdx,endIdx=string.find(buffDesc, "{1}")
                buffDesc=string.sub(buffDesc,1,startIdx-1)..(techCfg.spEffect[2]*100)..string.sub(buffDesc,endIdx+1)
            end
            totalAddValueStr = (techCfg.spEffect[2]*100*techLv).."%"
        end

    end
    if addStr then
        return buffDesc, totalAddValueStr
    end
    return buffDesc, totalAddValueStr
end

-- 获取天赋描述
function warAirShipStrengApi:getTFDesc(tfId, techLv)
    if tfId == nil then
        do return "" end
    end
    local techCfg=airshipCfg.talent[tfId]
    local slv = math.max(techLv, 1)
    local techType=techCfg.skillType --techType=科技类型 1=普通科技，2=核心科技
    local buffDesc="airship_skill_desc_"..tfId.."_"..techCfg.descType[slv]
    local parmTb={}
    local attributeTb = {}
    -- 1=百分比型，2=数值型，3=属性文本，4=战舰文本，5=技能文本）；
    for k,v in pairs(techCfg.valueType[slv]) do
        local value=techCfg.value[slv][k]
        local valueStr = "--"
        if v==1 then
            table.insert(parmTb, value*100)
            valueStr = (value*100).."%"
        elseif v==2 then
            table.insert(parmTb, value)
            valueStr = value
            if k == 5 and tfId == "s5" then -- 反伤上限是个百分比，要加个百分号
                valueStr = value.."%"
            end
        elseif v==3 then
            table.insert(parmTb, getlocal("property_"..value))
            valueStr = getlocal("property_"..value)
        elseif v==4 then
            table.insert(parmTb, getlocal("ship_name"..value))
            valueStr = getlocal("ship_name"..value)
        elseif v==5 then
            table.insert(parmTb, getlocal("airship_skill_name_"..value))
            valueStr = getlocal("airship_skill_name_"..value)
        end

        if self:checkTfTitleCanAdd(tfId, k) == true then
            table.insert(attributeTb, valueStr)
        end
    end
    buffDesc=getlocal(buffDesc, parmTb)
    return buffDesc, attributeTb
end

-- 过滤掉天赋技能等级信息里不需要展示的title
function warAirShipStrengApi:checkTfTitleCanAdd(tfId, columnNum)
    local isAdd = true
    local showCfg = warAirShipVoApi:getCfg("talent")[tfId].isShow
    local isAdd = true
    if showCfg[columnNum] and showCfg[columnNum] == 0 then
        isAdd = false
    end

    return isAdd
end

-- 过滤掉组装技能技能等级信息里不需要展示的title
function warAirShipStrengApi:checkHxTitleCanAdd(hxID, columnNum)
    local showCfg = warAirShipVoApi:getCfg("skill")[hxID].isShow
    local isAdd = true
    if showCfg[columnNum] and showCfg[columnNum] == 0 then
        isAdd = false
    end
    return isAdd
end

-- 某个天赋技能等级信息的属性标题、属性值
function warAirShipStrengApi:getTFLvInfoData(tfId)
    local skillCfg = warAirShipVoApi:getCfg("talent")[tfId]
    local titleTb = {}
    local valueTb = {}
    local maxLv = SizeOfTable(skillCfg.valueType)
    local rowNum = maxLv

    local valueTypeTb = skillCfg.valueType[maxLv]
    local columnNum = SizeOfTable(valueTypeTb)

    -- 标题
    table.insert(titleTb, getlocal("alliance_scene_level"))
    for i = 1, columnNum, 1 do
        local isAdd = self:checkTfTitleCanAdd(tfId, i)
        if isAdd == true then
            table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_"..tfId.."_"..i))
        end
    end

    -- 每级各个属性的值
    for j = 1, maxLv, 1 do
        local desc, attributeTb = self:getTFDesc(tfId, j)
        table.insert(valueTb, attributeTb)
    end
    return titleTb, valueTb
end

-- 某个武器等级信息的属性标题、属性值
function warAirShipStrengApi:getHXLvInfoData(hxID)
    local hxCfg = warAirShipVoApi:getCfg("skill")[hxID]
    local titleTb = {}
    local valueTb = {}
    local maxLv = SizeOfTable(hxCfg.valueType)
    local rowNum = maxLv

    local valueTypeTb = hxCfg.valueType[maxLv]
    local columnNum = SizeOfTable(valueTypeTb)

    -- 标题
    table.insert(titleTb, getlocal("alliance_scene_level"))
    for i = 1, columnNum, 1 do
        local isAdd = self:checkHxTitleCanAdd(hxID, i)
        if isAdd == true then
            if hxID == "s101" or hxID == "s102" or hxID == "s103" or hxID == "s104" or hxID == "s105" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s101_"..i))
            elseif hxID == "s106" or hxID == "s107" or hxID == "s108" or hxID == "s109" or hxID == "s110" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s106_"..i))
            elseif hxID == "s111" or hxID == "s112" or hxID == "s113" or hxID == "s114" or hxID == "s115" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s111_"..i))
            elseif hxID == "s121" or hxID == "s122" or hxID == "s123" or hxID == "s124" or hxID == "s125" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s121_"..i))
            elseif hxID == "s126" or hxID == "s127" or hxID == "s128" or hxID == "s129" or hxID == "s130" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s126_"..i))
            elseif hxID == "s139" or hxID == "s140" or hxID == "s141" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s139_"..i))
            elseif hxID == "s143" or hxID == "s144" or hxID == "s145" or hxID == "s146" or hxID == "s147" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s143_"..i))
            elseif hxID == "s148" or hxID == "s149" or hxID == "s150" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s148_"..i))
            elseif hxID == "s152" or hxID == "s153" or hxID == "s154" or hxID == "s155" or hxID == "s156" then
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_s152_"..i))
            else
                table.insert(titleTb, getlocal("warAirShip_lb_talentTitle_"..hxID.."_"..i))
            end
        end

    end

    -- 每级各个属性的值
    for j = 1, maxLv, 1 do
        local nameStr,descStr, attributeTb = warAirShipVoApi:getSkillDesc(hxID, j)
        table.insert(valueTb, attributeTb)
    end
    return titleTb, valueTb
end

function warAirShipStrengApi:getHxIconPic(sid)
    if sid==nil then
        return nil
    end
    return "warAirShip_hx_icon_"..sid..".png"
end

function warAirShipStrengApi:getItemByPid(pid)
    local item={}
    item["airs"]={}
    item["airs"][pid]=warAirShipVoApi:getNumByPid(pid)
    item=FormatItem(item)[1]

    return item
end

-- 获取建筑等级给飞艇的内政加成
function warAirShipStrengApi:getJC()
    local buildLv=warAirShipVoApi:getBuildLv()
    if buildLv then
        local buildCfg=buildingCfg[20]
        local buildType=tonumber(Split(buildCfg.buffEffectType,",")[buildLv])
        local buildValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv])

        if buildType~=1 then
            buildType=tonumber(Split(buildCfg.buffEffectType,",")[buildLv-1])
            buildValue=tonumber(Split(buildCfg.buffEffectValue,",")[buildLv-1])
        end

        -- local value=1*(1+buildValue)
        return buildValue*100
    else
        return 0
    end
end

-- 是否已经装配 nil未装配 a1
function warAirShipStrengApi:getHXState(hid)
    local shipTb=warAirShipVoApi:getAllShipInfo()
    for k,v in pairs(shipTb) do
        for m,n in pairs(v.dragTb) do
            if m==hid then
                return k
            end
        end
    end
    return nil
end

