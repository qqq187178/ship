--基地皮肤管理类
baseSkinVoApi={
    initFlag = false,--是否已经初始化皮肤数据
    ownSkinIdTb = nil,--拥有的皮肤ID集合
    useSkinId = nil,--当前正在使用的皮肤ID
    BASE_TYPE = 6,--类型：玩家基地
    require "luascript/script/config/gameconfig/baseSkinCfg"
}

--每次重新打开战力引导页面时下面的数据要刷新
function baseSkinVoApi:clear()
    self.initFlag = false
    self.ownSkinIdTb = nil
    self.useSkinId = nil
end

-- 获取当前主基地展示皮肤
function baseSkinVoApi:getCurSkin(cell, posTb, isShowEff, showW)
    local pic=baseSkinVoApi:getUseBuildingPic() or "zhu_ji_di_building.png"
    local baseSp = G_addSp(cell, posTb, pic, {anchorCcp=ccp(0.5,0.5)})
         
    if isShowEff then   
        local showSkinId=self:getUseSkinId()
        local skinCfg = baseSkinVoApi:getSkinCfgById(showSkinId)

        -- print("jfslfjdslf......", showSkinId, skinCfg and skinCfg.id and skinCfg.cmdCenter)
        if skinCfg and skinCfg.id and skinCfg.cmdCenter then
            if showSkinId==36 then
                G_addMainBuildAnimateForSkin23(baseSp,baseSp:getContentSize().width /2 - 40 ,baseSp:getContentSize().height /2 , 1)
            elseif showSkinId==37 then
                G_addMainBuildAnimateForSkin24(baseSp,baseSp:getContentSize().width /2 - 30 ,baseSp:getContentSize().height /2 - 100 , 1, false)
            elseif showSkinId==40 then
                G_addMainBuildAnimateForSkin27(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10 , 1, false)
            elseif showSkinId==41 then
                G_addMainBuildAnimateForSkin28(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10 , 1, false)
            elseif showSkinId==42 then
                G_addMainBuildAnimateForSkin29(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10)
            elseif showSkinId==43 then
                G_addMainBuildAnimateForSkin30(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==44 then
                G_addMainBuildAnimateForSkin31(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==22 then
                G_addMainBuildAnimateForSkin9(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1)
            elseif showSkinId==28 then
                G_addMainBuildAnimateForSkin15(baseSp,baseSp:getContentSize().width /2 - 13 ,baseSp:getContentSize().height/2 - 36)
            elseif showSkinId==45 then
                G_addMainBuildAnimateForSkin32(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==46 then
                G_addMainBuildAnimateForSkin33(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==47 then
                G_addMainBuildAnimateForSkin34(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==48 then
                G_addMainBuildAnimateForSkin35(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==49 then
                G_addMainBuildAnimateForSkin36(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==50 then
                G_addMainBuildAnimateForSkin37(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1,false)
            elseif showSkinId==53 then
                G_addMainBuildAnimateForSkin53(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 0.8,false)
            elseif showSkinId==54 then
                G_addMainBuildAnimateForSkin54(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==55 then
                G_addMainBuildAnimateForSkin55(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
            elseif showSkinId==56 then
                G_addMainBuildAnimateForSkin56(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==57 then
                G_addMainBuildAnimateForSkin57(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==58 then
                G_addMainBuildAnimateForSkin58(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==59 then
                G_addMainBuildAnimateForSkin59(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==60 then
                G_addMainBuildAnimateForSkin60(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 1.2,false)
                baseSp:setOpacity(0)
            elseif showSkinId==61 then
                G_addMainBuildAnimateForSkin61(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==62 then
                G_addMainBuildAnimateForSkin62(baseSp,baseSp:getContentSize().width /2 - 40 ,baseSp:getContentSize().height /2+ 70, 1.7,false)
                baseSp:setOpacity(0)
            elseif showSkinId==63 then
                G_addMainBuildAnimateForSkin63(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 0.8,false)
                baseSp:setOpacity(0)
            elseif showSkinId==64 then
                G_addMainBuildAnimateForSkin64(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 1.2,false)
                baseSp:setOpacity(0)
            elseif showSkinId==65 then
                G_addMainBuildAnimateForSkin65(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2 - 10, 1.2,false)
                baseSp:setOpacity(0)
            elseif showSkinId==67 then
                G_addMainBuildAnimateForSkin67(baseSp,baseSp:getContentSize().width /2 ,baseSp:getContentSize().height /2+ 20, 1.2,false)
                baseSp:setOpacity(0)
            elseif showSkinId==97 then
                G_addMainBuildAnimateForSkin97(baseSp,baseSp:getContentSize().width /2 + 35,baseSp:getContentSize().height /2 -20, 1,false)
                baseSp:setOpacity(0)
            elseif showSkinId==98 then
                G_addMainBuildAnimateForSkin98(baseSp,baseSp:getContentSize().width /2 + 35,baseSp:getContentSize().height /2 -20, 1,false)
                baseSp:setOpacity(0)
            elseif showSkinId==99 then
                G_addMainBuildAnimateForSkin99(baseSp,baseSp:getContentSize().width /2 + 35,baseSp:getContentSize().height /2 -20, 1,false)
                baseSp:setOpacity(0)
            elseif showSkinId==100 then
                G_addMainBuildAnimateForSkin100(baseSp,baseSp:getContentSize().width/2, baseSp:getContentSize().height/2, 1,false)
                baseSp:setOpacity(0)
            elseif showSkinId==101 then
                G_addMainBuildAnimateForSkin101(baseSp,baseSp:getContentSize().width/2, baseSp:getContentSize().height/2, 1,false)
                baseSp:setOpacity(0)
            elseif showSkinId==102 then
                G_addMainBuildAnimateForSkin102(baseSp,baseSp:getContentSize().width/2, baseSp:getContentSize().height/2, 1,false)
                baseSp:setOpacity(0)
            else
                G_getMainBuildAddSkin(skinCfg.id, baseSp, nil, nil, nil, false)
            end
            if showSkinId==34 then
                baseSp:setOpacity(0)
            elseif showSkinId==36 then
                baseSp:setOpacity(0)
                baseSp:setScale(2.5)
            elseif showSkinId==25 then
                baseSp:setPositionX(posTb.x-100)
            elseif showSkinId==37 then
                baseSp:setOpacity(0)
                baseSp:setPositionY(baseSp:getPositionY() - 60)
            elseif showSkinId==39 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-40)
                baseSp:setPositionY(posTb.y+ 30)
            elseif showSkinId==40 or showSkinId==41 then
                baseSp:setOpacity(0)
                -- baseSp:setPositionX(posTb.x-40)
                -- baseSp:setPositionY(posTb.y+ 30)
            elseif showSkinId == 42 then
                baseSp:setOpacity(0)
            elseif showSkinId == 22 then
                baseSp:setOpacity(0)
            elseif showSkinId == 45 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-60)
                baseSp:setPositionY(posTb.y+15)
            elseif showSkinId == 48 then
                baseSp:setOpacity(0)
            elseif showSkinId == 49 then
                baseSp:setOpacity(0)
            elseif showSkinId == 50 then
                baseSp:setOpacity(0)
            elseif showSkinId == 51 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-50)
                baseSp:setPositionY(posTb.y-10)
            elseif showSkinId == 52 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-30)
                baseSp:setPositionY(posTb.y-30)
            elseif showSkinId == 53 then
                baseSp:setOpacity(0)
            elseif showSkinId == 55 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-30)
                baseSp:setPositionY(posTb.y-30)
            elseif showSkinId == 66 then
                baseSp:setOpacity(0)
            elseif showSkinId == 68 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-10)
                baseSp:setPositionY(posTb.y+30)
            elseif showSkinId == 69 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-10)
                baseSp:setPositionY(posTb.y-50)
            elseif showSkinId == 70 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-30)
                baseSp:setPositionY(posTb.y-50)
            elseif showSkinId == 71 then
                baseSp:setOpacity(0)
                -- baseSp:setPositionX(posTb.x-50)
                -- baseSp:setPositionY(posTb.y+50)
            elseif showSkinId == 72 or showSkinId == 73 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x+55)
                baseSp:setPositionY(posTb.y-50)
            elseif showSkinId >= 74 then
                baseSp:setOpacity(0)
            elseif showSkinId == 76 then
                baseSp:setOpacity(0)
                baseSp:setPositionX(posTb.x-50)
                -- baseSp:setPositionY(posTb.y+50)
            elseif showSkinId == 89 then
                baseSp:setPositionX(posTb.x-50)
            end
        end
    end
    baseSp:setScale(showW/G_getW(baseSp))
    if self:getUseSkinId()==38 then
        baseSp:setScale(1.5)
    elseif self:getUseSkinId()==57 then
        baseSp:setScale(1)
    elseif self:getUseSkinId()==58 then
        baseSp:setScale(1.05)
    elseif self:getUseSkinId()==66 or self:getUseSkinId()==68 then
        baseSp:setScale(1.3)
    elseif self:getUseSkinId()==69 then
        baseSp:setScale(1.0)
    elseif self:getUseSkinId()==70 then
        baseSp:setScale(1.2)
    elseif self:getUseSkinId()==72 or self:getUseSkinId()==73 then
        baseSp:setScale(1.3)
    elseif self:getUseSkinId()==74 or self:getUseSkinId()==77 or self:getUseSkinId()==80 then
        baseSp:setScale(1.2)
    elseif self:getUseSkinId()==76 then
        baseSp:setScale(1.35)
    elseif self:getUseSkinId()==78 then
        baseSp:setScale(1.25)
    elseif self:getUseSkinId()==81 then
        baseSp:setScale(1.2)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    elseif self:getUseSkinId()==82 then
        baseSp:setScale(1.2)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    elseif self:getUseSkinId()==83 then
        baseSp:setScale(1.2)
        baseSp:setPositionX(G_getPx(baseSp)-150)
        baseSp:setPositionY(G_getPy(baseSp)-70)
    elseif self:getUseSkinId()==84 then
        baseSp:setScale(1.2)
        baseSp:setPositionX(G_getPx(baseSp)-150)
        baseSp:setPositionY(G_getPy(baseSp)-150)
    elseif self:getUseSkinId()==85 then
        baseSp:setScale(1.0)
        baseSp:setPositionX(G_getPx(baseSp)-80)
        baseSp:setPositionY(G_getPy(baseSp)-80)
    elseif self:getUseSkinId()==86 then
        baseSp:setScale(1.0)
        baseSp:setPositionX(G_getPx(baseSp)-30)
        baseSp:setPositionY(G_getPy(baseSp)-30)
    elseif self:getUseSkinId()==87 then
        baseSp:setScale(1.3)
        baseSp:setPositionX(G_getPx(baseSp)-65)
        baseSp:setPositionY(G_getPy(baseSp))
    elseif self:getUseSkinId()==88 then
        baseSp:setScale(1.3)
        baseSp:setPositionX(G_getPx(baseSp)-40)
        baseSp:setPositionY(G_getPy(baseSp)-20)
    elseif self:getUseSkinId()==89 then
        baseSp:setScale(1.3)
        baseSp:setPositionX(G_getPx(baseSp)-65)
        baseSp:setPositionY(G_getPy(baseSp))
    elseif self:getUseSkinId()==90 then
        baseSp:setScale(1.3)
        baseSp:setPositionX(G_getPx(baseSp)-65)
        baseSp:setPositionY(G_getPy(baseSp))
    elseif self:getUseSkinId()==96 or self:getUseSkinId()==97 then
        baseSp:setScale(1)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    elseif self:getUseSkinId()==98 then
        baseSp:setScale(1)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    elseif self:getUseSkinId()==99 then
        baseSp:setScale(1)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    elseif self:getUseSkinId()==101 or self:getUseSkinId()==102 then
        baseSp:setScale(1)
        baseSp:setPositionX(G_getPx(baseSp)-36)
    end
    return baseSp
end
--获得默认的基地皮肤图片
function baseSkinVoApi:getDefaultSkinPic()
    local picName = "world_island_"..self.BASE_TYPE..".png"
    -- 判断军衔皮肤开关
    if base.baseSkinSwitch==1 then
        -- 军衔皮肤
        require "luascript/script/config/gameconfig/rankCfg"
        local rankLv = playerVoApi:getRank()
        local cfg = rankCfg.rank[rankLv]
        if cfg then
            if cfg.skinId then
                picName = "world_island_"..self.BASE_TYPE.."_"..cfg.skinId..".png"
            end
        end
    end
    return picName
end

function baseSkinVoApi:getSkinPicByCfgId(skinId)
    skinId = tonumber(skinId)
    if baseSkinCfg[skinId] then
        return baseSkinCfg[skinId].pic,baseSkinCfg[skinId].id
    end
    return nil
end

function baseSkinVoApi:getSkinCfgById(skinId)
    skinId = tonumber(skinId)
    if baseSkinCfg[skinId] then
        return baseSkinCfg[skinId]
    end
    return nil
end

-- function baseSkinVoApi:getSkinCfgNum()
--     if baseSkinCfg then
--         return SizeOfTable(baseSkinCfg)
--     end
--     return 0
-- end

function baseSkinVoApi:getShowSkinIndexTb()
    local skinTb = {0}--0代表默认皮肤
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if baseSkinCfg then
        for i=1,SizeOfTable(baseSkinCfg) do
            if G_isZhCNorZhTW() == false and (baseSkinCfg[i].areaShow == 0 or baseSkinCfg[i].areaShow == 2) then
                if baseSkinCfg[i].id and baseSkinCfg[i].isShow == 1 and ((state == true and baseSkinCfg[i].id ~=25) or state ~= true) then
                    if i > 12 then
                        if i == 15 and skinTb[2] and skinTb[2] == 14 then
                        table.insert(skinTb,3,i)--15皮肤要显示在14的后面 
                        else
                        table.insert(skinTb,2,i)
                        end
                    else
                        table.insert(skinTb,i)
                    end
                end
            elseif  G_isZhCNorZhTW() == true and (baseSkinCfg[i].areaShow == 0 or baseSkinCfg[i].areaShow == 1) then
                if baseSkinCfg[i].id and baseSkinCfg[i].isShow == 1 and ((state == true and baseSkinCfg[i].id ~=25) or state ~= true) then
                    if i > 12 then
                        if i == 15 and skinTb[2] and skinTb[2] == 14 then
                        table.insert(skinTb,3,i)--15皮肤要显示在14的后面 
                        else
                        table.insert(skinTb,2,i)
                        end
                    else
                        table.insert(skinTb,i)
                    end
                end
            end
        end
    end
    if state == true then
        table.insert(skinTb,2,25)--这次引导玩家使用25号皮肤
    end
    return skinTb
end

function baseSkinVoApi:getSkinDayCfg(skinId,dayIndex)
    if skinId and dayIndex and skinId > 0 and dayIndex > 0 then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg and skinCfg.days and dayIndex <= SizeOfTable(skinCfg.days) then
            return skinCfg.days[dayIndex]
        end
    end
    return nil
end

--获得某皮肤的使用属性
-- 使用属性包含shipType1、attUp1两个字段，当当前皮肤生效（永久型的被选中，或限时皮肤生效且useAttExist=1），则相应shipType1的船类型（如果没有shipType1字段则表示对所有舰船生效）战斗时将增加attUp1相应的属性。
function baseSkinVoApi:getUseAtt(skinId,day)
    if skinId and day then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg then
            if day == 0 or (day > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1
            end
        end
    end
    return nil
end

--获得某皮肤的拥有属性
-- 拥有属性包含shipType2、attUp2、spAttUp三个字段，
-- 当玩家获得永久皮肤时即生效，
-- 对于shipType2的船类型（如果没有shipType2字段则表示对所有舰船生效）直接加上相应的attUp2相应的属性（注意与使用属性的区别，这个是类似养成线一样累加加上。）另外如果有spAttUp则相应增加数值。
function baseSkinVoApi:getOwnAtt(skinId,day)
    if skinId and day and day == 0 then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg then
            return skinCfg.attUp2, skinCfg.shipType2, skinCfg.spAttUp
        end
    end
    return nil
end

--返回道具获取方式的组织格式
function baseSkinVoApi:getListByPropId(propId)
    local getList = {}
    if propId == "p3001" then--水晶世界装扮7天 
        table.insert(getList,{"baseSkin",1})--商店购买获取
    end
    if propId == "p3027" or propId=="p3028" or propId =="p3030" then
        table.insert(getList,{"baseSkin","pfzm"})--后续活动产出
    elseif propId == "p3048" then
        table.insert(getList,{"baseSkin",2})--四周年庆定制的限定基地皮肤产出
    elseif propId == "p8074" then
        table.insert(getList,{"armyUniform",1})
    else
        table.insert(getList,{"baseSkin","baseSkin"})--后续活动产出
    end
    return getList
end

--初始化皮肤数据
function baseSkinVoApi:initData(skinData,isInit)
    local perUseSkinId = self.useSkinId
    if skinData then
        if skinData.skins then
            self.ownSkinIdTb = skinData.skins
        end
        if skinData.skin then
            self.useSkinId = skinData.skin
        end

        if isInit ~= true and self.useSkinId ~= perUseSkinId then
            local events={}
            local statusCd = baseSkinVoApi:getSkinDataById(self.useSkinId)
            if statusCd > 0 then
                events["base_skin_0"] = {type=1}--使用限时皮肤
            else
                events["base_skin_1"] = {type=1}--使用永久皮肤
            end
            statisticsHelper:behaviorEvents(events)
        end

        self.initFlag = true
    end
end

--获得当前正在使用的玩家皮肤
function baseSkinVoApi:getUseSkinId()
    if self.useSkinId and self.useSkinId > 0 then
        local statusCd = self:getSkinDataById(self.useSkinId)
        if statusCd == 0 or (statusCd > 0 and base.serverTime <= statusCd) then
            return self.useSkinId,statusCd
        end
    end
    return 0,0
end

-- 获取当前地图状态下各个主基地皮肤展示需要调整的缩放比例
function baseSkinVoApi:getSkinShowScale()
    local buildSpPic = "zhu_ji_di_building.png"
    local pic = baseSkinVoApi:getUseBuildingPic()
    if pic then
        buildSpPic = pic
    elseif base.worldCupSwitch == 1 then
        if base.worldCupVersion == 3 then
            buildSpPic = "mainBuildCup.png"
        elseif base.worldCupVersion == 4 then
            buildSpPic = "mainBuildCup_v5.png"
        end                        
    end

    local scaleValue = 1.0
    if buildSpPic == "zhu_ji_di_building.png" or buildSpPic == "mainBuildCup.png" then
        scaleValue = 0.85
    elseif buildSpPic == "mainBuildCup_v5.png" then
        scaleValue=0.8
    elseif buildSpPic == "mainBuild_forSkin_1.png" then
        scaleValue=0.8
    elseif buildSpPic == "mainBuild_forSkin_2.png" then
        scaleValue=0.9
    elseif buildSpPic == "mainBuild_forSkin_5.png" then
        scaleValue=0.8
    elseif buildSpPic == "mainBuild_forSkin_6.png" then
        scaleValue=0.8
    elseif buildSpPic == "mainBuild_forSkin_7.png" then
        scaleValue=0.85
    elseif buildSpPic == "mainBuild_forSkin_12.png" then
        scaleValue=0.8
    end
    return scaleValue
end
--当前指挥中心所使用皮肤
function baseSkinVoApi:getUseBuildingPic()
    if base.baseSkinSwitch2 == 1 then
        local skinId = self:getUseSkinId()
        if skinId and skinId > 0 then
            local skinCfg = self:getSkinCfgById(skinId)
            if skinCfg and skinCfg.cmdCenter then
                return skinCfg.cmdCenter
            end
        end
    end
    return nil
end

--当前指挥中心所使用皮肤对应小图标
function baseSkinVoApi:getUseBuildingPicIcon()
    if base.baseSkinSwitch2 == 1 then
        local skinId = self:getUseSkinId()
        if skinId and skinId > 0 then
            local skinCfg = self:getSkinCfgById(skinId)
            if skinCfg and skinCfg.cmdIcon then
                return skinCfg.cmdIcon
            end
        end
    end
    return nil
end

--根据皮肤id获得该皮肤相关数据>0(过期时间),0(永久)
function baseSkinVoApi:getSkinDataById(skinId)
    if skinId == 0 then
        return 0
    end
    if skinId and self.ownSkinIdTb then
        return self.ownSkinIdTb[tostring(skinId)]
    end
    return nil
end

function baseSkinVoApi:getUseSkinAtt()
    if self.useSkinId then
        local skinCfg = self:getSkinCfgById(self.useSkinId)
        local statusCd = self:getSkinDataById(self.useSkinId)
        if skinCfg and statusCd then
            if statusCd == 0 or (statusCd > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1
            end
        end
    end
    return nil
end

function baseSkinVoApi:getTroopsAdd()
    local troopsAdd = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.add then
        troopsAdd = spAttUpAll.add
    end
    return troopsAdd
end

function baseSkinVoApi:getTotalAtt()
    local attUpForAll = {}
    local spAttUpAll = {}
    if self.ownSkinIdTb then
        for k,v in pairs(self.ownSkinIdTb) do
            if v and v == 0 then
                local skinCfg = self:getSkinCfgById(k)
                if skinCfg then
                    if skinCfg.attUp2 then
                        for k2,v2 in pairs(skinCfg.attUp2) do
                            if attUpForAll[k2] == nil then
                                attUpForAll[k2] = v2
                            else
                                attUpForAll[k2] = attUpForAll[k2] + v2
                            end
                        end
                    end

                    if skinCfg.spAttUp then
                        for k2,v2 in pairs(skinCfg.spAttUp) do
                            if spAttUpAll[k2] == nil then
                                spAttUpAll[k2] = v2
                            else
                                spAttUpAll[k2] = spAttUpAll[k2] + v2
                            end
                        end
                    end
                end
            end
        end
    end
    return attUpForAll,spAttUpAll
end

function baseSkinVoApi:getTotalBuffDescStr()
    local descTb = {}
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if attUpForAll then
        for k,v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    if spAttUpAll then
        for k,v in pairs(spAttUpAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    return descTb
end

function baseSkinVoApi:getBuffValueByKey(buffName)
    local buffValue = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll[buffName] then
        buffValue = spAttUpAll[buffName]
    end
    return buffValue
end


function baseSkinVoApi:getTotalBaseAtt(tankType)
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    local useAtt,useShipType = self:getUseSkinAtt()
    if useAtt then
        local useActive = true
        if useShipType then
            useActive = false
            for k,v in pairs(useShipType) do
                if v == tonumber(tankType) then
                    useActive = true
                    break
                end
            end
        end
        for k,v in pairs(useAtt) do
            if attUpForAll[k] then
                attUpForAll[k] = attUpForAll[k] + v
            else
                attUpForAll[k] = v
            end
        end
    end
    return attUpForAll
end

function baseSkinVoApi:showMainDialog(layerNum,tabIndex)
    local function showDialog()
        G_cancleLoginLoading()
        G_closeAllCommonDialog()
        require "luascript/script/game/scene/gamedialog/baseSkin/baseSkinDialog"
        require "luascript/script/game/scene/gamedialog/baseSkin/baseSkinAndWallMainDialog"
        local tabTb ={getlocal("base_skin_tab"),getlocal("base_wall_tab")}
        if baseMoveVoApi:checkOpen() == true then
            table.insert(tabTb,getlocal("baseMove_title"))
        end
        if tradeWarVoApi:checkOpen() == true then
            table.insert(tabTb,getlocal("tradeWar_skinTitle"))
        end
        local tabIndex = tabIndex or 0
        local td=baseSkinAndWallMainDialog:new(tabIndex)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("baseSkin_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    G_showLoginLoading()
    if self.initFlag == true then
        showDialog()
    else
        self:getBaseSkinData(showDialog)
    end
end

function baseSkinVoApi:showSkinPropInfoDialog(item,layerNum,callback,type)
    require "luascript/script/game/scene/gamedialog/baseSkin/skinPropInfoSDialog"
    local sd=skinPropInfoSDialog:new(item)
    local dialog= sd:init(layerNum,callback,type)
end

--获取皮肤数据
function baseSkinVoApi:getBaseSkinData(callback)
    if base.baseSkinSwitch2 == 0 then--开完未开
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
        do return end
    end

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.baseskin then
                self:initData(sData.data.baseskin,true)
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:baseSkinInitRequest(onRequestEnd)
end

--更换已获得皮肤
function baseSkinVoApi:changeSkin(skinId,callback,layerNum)
    if base.baseSkinSwitch2 == 0 then--开完未开
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
        do return end
    end

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.baseskin then
                self:initData(sData.data.baseskin)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("baseSkin_changeSuccess"),30)
                if callback then
                    callback()
                end
                -- 如果玩家游戏设置里面装扮的开关是关闭的，则需要提示玩家
                if worldBaseVoApi:getShowSkinFlag()~=true then
                    local function setShowSkinSetting( ... )
                        -- 先复位按钮状态，等数据返回成功之后再设置按钮状态
                        local function gameSettingsCallback(fn,data)
                            if base:checkServerData(data)==true then
                                CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
                                CCUserDefault:sharedUserDefault():flush()
                                worldBaseVoApi:showBaseSkin(true)
                            end
                        end
                        local sid="s"..5
                        local autoSwitch=1
                        socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setShowSkinSetting,getlocal("dialog_title_prompt"),getlocal("player_skin_switch_prompt"),nil,layerNum+1,nil,nil,nil,getlocal("open_setting"))
                else
                    -- 刷新世界地图上的建筑
                    worldBaseVoApi:refreshBaseData()
                end
            end
        end
    end
    socketHelper:baseSkinChangeRequest(skinId,onRequestEnd)
end

--使用道具获得新皮肤
function baseSkinVoApi:changeSkinByUseProp(skinId,propId,callback,layerNum)
    if skinId and propId then
        local propNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) or 0
        if propNum <= 0 then--道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
            do return end
        end
        -- 使用皮肤类道具
        if propCfg[propId].useGetBaseskin == nil then
            do return end
        end

        -- 准备使用的装扮id
        local useSkinId = propCfg[propId].useGetBaseskin.id
        local nowSkinId = self:getUseSkinId()
        local refreshSkin = false
        if useSkinId~=nowSkinId then
            refreshSkin = true
        else
            -- 如果当前开关打开，显示基地装扮
            if worldBaseVoApi:getShowSkinFlag()==true then
                refreshSkin = false
            else
                refreshSkin = true
            end
        end


        local function usePropsCallback()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                        if sData.data.baseskin then
                            self:initData(sData.data.baseskin)
                        end
                    end
                    if callback then
                        callback()
                    end
                    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
                    if state == "end" then
                        chapterTaskVoApi:stopCurStep()
                        G_closeAllCommonDialog()
                        chapterTaskGuide:toNextStep({index=4,havePanel=true},"chapterTask",curStep,curIdx)
                    end

                    -- 需要刷新自己在直接的基地外观
                    if refreshSkin == true then
                        -- 如果玩家游戏设置里面装扮的开关是关闭的，则需要提示玩家
                        if worldBaseVoApi:getShowSkinFlag()~=true then
                            local function setShowSkinSetting( ... )
                                -- 先复位按钮状态，等数据返回成功之后再设置按钮状态
                                local function gameSettingsCallback(fn,data)
                                    if base:checkServerData(data)==true then
                                        CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
                                        CCUserDefault:sharedUserDefault():flush()
                                        worldBaseVoApi:showBaseSkin(true)
                                    end
                                end
                                local sid="s"..5
                                local autoSwitch=1
                                socketHelper:gameSettings(sid,autoSwitch,gameSettingsCallback)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setShowSkinSetting,getlocal("dialog_title_prompt"),getlocal("player_skin_switch_prompt"),nil,layerNum+1,nil,nil,nil,getlocal("open_setting"))
                        else
                            -- 刷新世界地图上的建筑
                            worldBaseVoApi:refreshBaseData()
                        end
                    end
                end
            end
            socketHelper:useProc(tonumber(RemoveFirstChar(propId)),nil,callbackUseProc)
        end
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if useSkinId~=nowSkinId and nowSkinId ~= 0 or state == true then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropsCallback,getlocal("dialog_title_prompt"),getlocal("baseSkin_use_prompt",{getlocal(propCfg[propId].name)}),nil,layerNum+1)
        else
            usePropsCallback()
        end
    end
end

-- 皮肤名字
function baseSkinVoApi:getBaseSkinName(skinId)
    local cfg = self:getSkinCfgById(skinId)
    local nameStr = getlocal(cfg.name)
    return nameStr
end

function baseSkinVoApi:checkOwnSkin(skinId)
    local ownFlag = self:getSkinDataById(skinId)
    if ownFlag ~= nil then
        return true
    end
    local cfg = self:getSkinCfgById(skinId)
    local propId = tonumber(RemoveFirstChar(cfg.permanentProp))
    if bagVoApi:getItemNumId(propId) > 0 then
        return true
    end
    return false
end

function baseSkinVoApi:getPropList(skinId)
    local temp = {}
    local temp1 = {}        --去重
    local statusCd = self:getSkinDataById(skinId)
    local skinCfg = self:getSkinCfgById(skinId)
    if skinCfg then
        local useDays = skinCfg.days
        local useProps = skinCfg.itemId
        for key, value in pairs(useDays) do
            local p = {}
            p[useProps[key]] = 1
            local state = -1  --未拥有
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(useProps[key]))) or 0
            if propNum > 0 then
                state = 1     --已经拥有
            end
            if not temp1[value] then
                temp1[value] = value
                temp[#temp + 1] = {pro = {p = p},day = value,state = state,propId = useProps[key]}
            end
        end
    end
    table.sort(temp,function(t1,t2)
        return t1.day < t2.day
    end)
    return temp
end
