resourceWarTroopsInfoDialog={

}

function resourceWarTroopsInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.closeBtn=nil

    self.tv = nil
    self.tankTb=nil
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=G_t5
    self.resTb=nil
    return nc;

end

function resourceWarTroopsInfoDialog:init(troopsInfo,layerNum, tIdx)
    self.mapIdx=troopsInfo[1]
    self.troopsTb=troopsInfo[3]
    self.tankTb=self.troopsTb.fleetInfo
    self.layerNum=layerNum+1;
    self.tIdx=tIdx
    local vo,mapIdx=resourcesWarVoApi:getSelfTroopsVoTb(self.tIdx)

    local function tmpFunc()
    
    end
    
    self.thisW=620
    self.thisH=920
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(rect)
    self.bgLayer:ignoreAnchorPointForPosition(false)
    self.bgLayer:setAnchorPoint(CCPointMake(0.5,0.5))
    self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(self.thisW*0.5, self.thisH*0.5)
    self.bgLayer:addChild(touchDialogBg, 1)

    G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_common_smallBg.png", CCRect(134, 100, 2, 1), CCSizeMake(self.thisW,self.thisH), {anchorCcp=ccp(0,0)} )

    local titleLb = GetTTFLabel(getlocal("fleetInfoTitle1"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_ColorGreen)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn,3)
    
    sceneGame:addChild(self.bgLayer,layerNum)
    -- table.insert(base.commonDialogOpened_WeakTb,self)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW,self.thisH-120),nil)
    self.tv:setPosition(ccp(0,80))
    self.tv:setAnchorPoint(ccp(0,0))
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)  

    local function cheFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.resourceFight then
                resourcesWarVoApi:updateData(sData.data.resourceFight)

                if sData.data.resourceFight.reward then
                    FormatItem2(sData.data.resourceFight.reward, true, true)
                end
                self:close()
                resourcesWarVoApi:refreshMap()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb25"),30)
            end
        end
        socketHelper:resourceWar_quit(self.tIdx, realSwitchSubTab)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 10), getlocal("resourceWar_lb12"), "ac_common_btn15.png", "ac_common_btn16.png", cheFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    
    local function gotoFun()
        self:close()
        resourcesWarVoApi:gotoCell(vo.sx, vo.sy, self.mapIdx)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 10), getlocal("resourceWar_lb13"), "ac_common_btn17.png", "ac_common_btn18.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function resourceWarTroopsInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW,self.thisH-200)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellVo,mapIdx=resourcesWarVoApi:getSelfTroopsVoTb(self.tIdx)
        -- local cellCfg=resourcesWarVo:getTroopsInfoTb()[self.tIdx][4]

        local vo=resourcesWarVoApi:getVo()
        local cfg=resourcesWarVoApi:getVo():getTroopsInfoTb()[self.tIdx][4]
        local cellCfg=resourceFightCfg.cellList[vo.group][cfg[1]][cfg[2]]

        local cellH=self.thisH-200
        local rd=FormatItem(cellCfg.reward)[1]
        local kNameStr=getlocal("resourceWar_res_name", {rd.name})
        local ctimeStr=tonumber(cellCfg.collectTime)
        local tstr="s"
        if ctimeStr>=3600 then
            ctimeStr=ctimeStr/3600
            tstr="h"
        elseif ctimeStr>=60 then
            ctimeStr=ctimeStr/60
            tstr="m"
        end
        local isjcq=resourcesWarVoApi:isjcq()
        local color=isjcq and G_ColorRed
        local info=resourcesWarVoApi:getVo().tInfoTb[self.tIdx]
        local dnum=resourcesWarVoApi:getBaseNum(tonumber(info[4]), base.serverTime)
        local kDescStr=getlocal("resourceWar_res_desc", {ctimeStr, tstr, rd.num*dnum, rd.name})
        local canDraw,drawNum=resourcesWarVoApi:getTroopsDrawTb(self.tIdx)
        rd.num=drawNum
        resourcesWarCellVoApi:getCellSp(cellCfg, cell, ccp(20, cellH-66), ccp(0,0.5))
        G_addLb(cell, ccp(136, cellH-30), kNameStr, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})
        G_addWrapLb(cell, ccp(136, cellH-80), kDescStr, G_getLS(22,18), 460, {anchorCcp=ccp(0,0.5), fColor=color})
        
        G_addLb(cell, ccp(136, cellH-110), getlocal("resourceWar_res_lb1", {self.mapIdx, cellVo.hNum, cellVo.lNum}), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})

        G_addSp(cell, ccp(self.thisW*0.5, 550), "ac_common_rd_title_bkg2.png", {anchorCcp=ccp(0.5,0.5), scaleX=2, scaleY=0.8})
        G_addLb(cell, ccp(self.thisW*0.5, 550), getlocal("resourceWar_tankInfo_lb1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

        G_addItem(cell, self.layerNum, ccp(self.thisW*0.5, 490), 50, rd, {anchorCcp=ccp(1,0.5), touchNum=3})
        G_addLb(cell, ccp(self.thisW*0.5, 490), getlocal("ac_redbagback_lb3", {FormatNumber(rd.num), FormatNumber(cellCfg.maxStore)}), 20, {anchorCcp=ccp(0, 0.5)})

        G_addSp(cell, ccp(self.thisW*0.5, 430), "ac_common_rd_title_bkg2.png", {anchorCcp=ccp(0.5,0.5), scaleX=2, scaleY=0.8})
        G_addLb(cell, ccp(self.thisW*0.5, 430), getlocal("resourceWar_tankInfo_lb2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

        self:showHeroOrTankNew(cell,self.thisW,400)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function resourceWarTroopsInfoDialog:showHeroOrTankNew(cell,tWidth,tHeight)
    local troopsBg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_content_bg.png",CCRect(10, 10, 1, 1),function ()end)
    troopsBg:setContentSize(CCSizeMake(tWidth-10,480))
    troopsBg:setTag(4534)
    troopsBg:setAnchorPoint(ccp(0.5,1))
    troopsBg:setPosition(ccp(tWidth/2,tHeight))
    cell:addChild(troopsBg)

    local bkgW=G_getW(troopsBg)


    local changeItem,changeMenu=G_addBtn_hero_tank_ai(troopsBg, self.layerNum, 2)
    local function changeHandler()
        local idx=changeItem:getSelectedIndex()+1
        self:changeHeroOrTankNew(idx,cell,self.layerNum,tHeight)
    end
    changeItem:registerScriptTapHandler(changeHandler)
    
    -- 是否显示超级武器
    local showSuperEquipFlag = false
    -- 显示超级武器按钮
    if base.superEquipSwitch==1 then
        if superEquipVoApi:getEquipTotalNum()>0 then
            showSuperEquipFlag = true
        end
    end
    -- 是否显示超级武器
    if showSuperEquipFlag == true then
        -- 获取此类型的超级装备id
        local superEquipId = self.troopsTb.equip
        -- print("~~~~~~superEquipId",superEquipId)
        if superEquipId==nil then
            -- 普通状态
            local equipSp1 = CCSprite:createWithSpriteFrameName("new_troop_switch_bg.png")
            local showEquipSp1 = CCSprite:createWithSpriteFrameName("new_troops_equip_shadow.png")
            showEquipSp1:setPosition(ccp(equipSp1:getContentSize().width/2,equipSp1:getContentSize().height/2))
            showEquipSp1:setScale(0.9)
            equipSp1:addChild(showEquipSp1)

            equipSp1:setAnchorPoint(ccp(0,0))
            equipSp1:setPosition(ccp(bkgW-equipSp1:getContentSize().width-4,4))
            troopsBg:addChild(equipSp1,1)
        else
            local isMaster,equipArr = superEquipVoApi:checkIfIsMasterById(superEquipId)
            local equipCfg
            local iconAndNameId
            local masterData
            if isMaster == true then
                if equipArr then
                    equipCfg = superEquipVoApi:getEquipCfgById(equipArr[1])
                    iconAndNameId = equipArr[12] or equipArr[1]
                else
                    masterData = superEquipVoApi:getSEMasterData(superEquipId)
                    if masterData == nil then
                        do return end
                     end
                    if masterData then
                        equipCfg = superEquipVoApi:getEquipCfgById(masterData.type)
                        iconAndNameId = masterData.id
                    end
                end
            else
                equipCfg = superEquipVoApi:getEquipCfgById(superEquipId)
                iconAndNameId = equipCfg.redKey or superEquipId
            end
            local iconStr = superEquipVoApi:getSuperEquipPicNameById(iconAndNameId)
            if equipCfg then
                -- 带有超级装备的按钮1
                local equipSp1 = CCSprite:createWithSpriteFrameName("new_troop_switch_bg.png")
                local showEquipSp1 = CCSprite:createWithSpriteFrameName(iconStr)
                showEquipSp1:setScale(0.7)
                showEquipSp1:setPosition(ccp(equipSp1:getContentSize().width/2,equipSp1:getContentSize().height/2-5))
                equipSp1:addChild(showEquipSp1)
                -- 装备名称
                local nameStr = superEquipVoApi:getEquipName(iconAndNameId)
                if equipCfg.lv>0 then
                    nameStr = nameStr.."+"..equipCfg.lv
                end

                local gsize = 18
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    gsize = 15
                end

                -- 显示名字
                local nameLb = GetTTFLabelWrap(nameStr,gsize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                nameLb:setAnchorPoint(ccp(0.5,0))
                nameLb:setPosition(ccp(equipSp1:getContentSize().width/2,5))
                equipSp1:addChild(nameLb)
                if isMaster == true then
                    local starSp,starPosX
                    local starSize = 15
                    local colorTab
                    if equipArr then
                        local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(equipArr)
                       colorTab = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
                    else
                       colorTab = masterData:getPosEquipColorTb()
                    end
                    local len = superEquipVoApi:getSEMasterMaxPos()
                    -- 装配位
                    for k=1,len do
                        starSp = CCSprite:createWithSpriteFrameName("seMaster_posColor_"..(colorTab[k] or 0)..".png")
                        starSp:setScale(starSize/starSp:getContentSize().width)
                        starPosX = equipSp1:getContentSize().width/2-19-starSize/2*(len-1)+starSize*(k-1)
                        starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
                        equipSp1:addChild(starSp)
                    end
                else

                    -- 文字变色
                    if equipCfg.color==2 then
                        nameLb:setColor(G_ColorEquipGreen)
                    elseif equipCfg.color==3 then
                        nameLb:setColor(G_ColorEquipBlue)
                    elseif equipCfg.color==4 then
                        nameLb:setColor(G_ColorEquipPurple)
                    elseif equipCfg.color==5 then
                        nameLb:setColor(G_ColorEquipOrange)
                    elseif equipCfg.color==6 then
                        nameLb:setColor(G_ColorRedFlower)
                    end
                    -- 星星
                    local starSp
                    local starPosX = equipSp1:getContentSize().width/2
                    local starSize = 15
                    local starPosXTb = G_getIconSequencePosx(1,starSize,5+starSize/2,equipCfg.color)
                    for k=1,equipCfg.color do
                        starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                        starSp:setScale(starSize/starSp:getContentSize().width)
                        starPosX = starPosXTb[k]--equipSp1:getContentSize().width/2-19-starSize/2*(equipCfg.color-1)+starSize*(k-1)
                        starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
                        equipSp1:addChild(starSp)
                    end
                end

                equipSp1:setAnchorPoint(ccp(0,0))
                equipSp1:setPosition(ccp(bkgW-equipSp1:getContentSize().width-4,4))
                troopsBg:addChild(equipSp1,1)

                local equipSkillStr = self.troopsTb.sequipSkill
                -- 添加装备技能图标
                if redEquipVoApi:techTreeOpen()==true and equipSkillStr then
                    local classId,skillId = redEquipVoApi:getClassAndSkillId(equipSkillStr)
                    local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
                    local skillIconSp1 = CCSprite:createWithSpriteFrameName(cfg.icon)
                    skillIconSp1:setAnchorPoint(ccp(0.5,0.5))
                    skillIconSp1:setPosition(90,118)
                    skillIconSp1:setScale(40/skillIconSp1:getContentSize().height)
                    equipSp1:addChild(skillIconSp1,10)
                end
            end
        end
    else
        local equipSp = CCSprite:createWithSpriteFrameName("new_troop_no_switch.png")
        equipSp:setAnchorPoint(ccp(1,0))
        equipSp:setPosition(ccp(bkgW-4,4))
        troopsBg:addChild(equipSp)
    end

    -- 是否显示飞机
    local showPlaneFlag = false
    -- 显示飞机按钮
    if base.plane==1 then
        local permitLevel = planeVoApi:getOpenLevel()
        if (permitLevel and playerVoApi:getPlayerLevel() >= permitLevel) or (planeVoApi:getPlaneTotalNum()>0) then
            showPlaneFlag = true
        end
    end

    -- 是否显示飞机
    if showPlaneFlag == true then
        -- 获取此类型的飞机id
        local planeId = self.troopsTb.plane
        -- print("~~~~~~~~打印飞机： ", planeId)
        if planeId==nil then
            -- self:showEmptyPlaneBtn(troopsBg)

            -- 普通状态
            local planeSp1 = CCSprite:createWithSpriteFrameName("new_troop_switch_bg.png")
            local showPlaneSp1 = CCSprite:createWithSpriteFrameName("new_troops_plane_shadow.png")
            showPlaneSp1:setPosition(getCenterPoint(planeSp1))
            showPlaneSp1:setScale(0.9)
            planeSp1:addChild(showPlaneSp1)
            
            planeSp1:setAnchorPoint(ccp(0,0.5))
            planeSp1:setPosition(ccp(bkgW-planeSp1:getContentSize().width-4,troopsBg:getContentSize().height/2))
            troopsBg:addChild(planeSp1,1)

        else
            -- self:showPlaneBtn(troopsBg,battlePlane,nil,0)
            -- 判断是否解锁飞机
            local planeVo=planeVoApi:getPlaneVoByPos(planeId)
            if planeVo then
                -- 显示飞机
                -- 带有飞机的按钮1
                local planeSp1 = CCSprite:createWithSpriteFrameName("new_troop_switch_bg.png")
                local showPlaneSp1,showNameLb1 = planeVoApi:getPlaneIconNoBg(planeSp1,planeVo.pid,18)
                showPlaneSp1:setPosition(ccp(planeSp1:getContentSize().width/2,planeSp1:getContentSize().height/2-5))
                planeSp1:addChild(showPlaneSp1)

                showNameLb1:setPosition(ccp(planeSp1:getContentSize().width/2,4+showNameLb1:getContentSize().height/2))

                
                planeSp1:setAnchorPoint(ccp(0,0.5))
                planeSp1:setPosition(ccp(bkgW-planeSp1:getContentSize().width-4,troopsBg:getContentSize().height/2))
                troopsBg:addChild(planeSp1,1)
            end
        end
    else
        local planeSp = CCSprite:createWithSpriteFrameName("new_troop_no_switch.png")
        planeSp:setAnchorPoint(ccp(1,0.5))
        planeSp:setPosition(ccp(bkgW-4,troopsBg:getContentSize().height/2))
        troopsBg:addChild(planeSp)
    end
    self.nullSpTb={}
    self:changeHeroOrTankNew(1,cell,self.layerNum,tHeight)
end


function resourceWarTroopsInfoDialog:changeHeroOrTankNew(cIdx,layer,layerNum,tHeight)
    local heroTb = self.troopsTb.hero
    local aiTb = self.troopsTb.aitroops
   -- 排列按钮
    for i=0,1,1 do
        for j=0,2,1 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(layer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                -- 有舰队或者将领才显示
                bgSp=CCSprite:createWithSpriteFrameName("new_troop_item_bg_2.png")
                bgSp:setTag(tag)
                bgSp:setOpacity(0)
                local tankX = 382-15
                local tankY = 82
                local yOff = 5
                bgSp:setPosition(tankX-(bgSp:getContentSize().width+3)*i,tHeight-tankY-bgSp:getContentSize().height*j-yOff*j)
                layer:addChild(bgSp,2)

                local bgSp1 = CCSprite:createWithSpriteFrameName("new_troop_item_bg_1.png")
                bgSp1:setPosition(bgSp:getPositionX(),bgSp:getPositionY())
                layer:addChild(bgSp1,1)

                G_initTroop(bgSp1, self.nullSpTb, tag, cIdx)

                local queueNum=CCSprite:createWithSpriteFrameName("troops_pos_"..tag..".png")
                queueNum:setAnchorPoint(ccp(1,0))
                queueNum:setPosition(ccp(bgSp1:getContentSize().width-8,8))   --(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                bgSp1:addChild(queueNum,1)

                -- 头顶文字背景
                local headNameBg=CCSprite:createWithSpriteFrameName("troops_name_bg.png")
                headNameBg:setAnchorPoint(ccp(0.5,0.5))
                headNameBg:setPosition(ccp(bgSp:getPositionX(),bgSp:getPositionY()+bgSp:getContentSize().height/2-20))
                headNameBg:setTag(65760+tag)
                headNameBg:setOpacity(0)
                layer:addChild(headNameBg,6)

                local gsize = 20
                if G_getCurChoseLanguage()=="en" then
                    gsize = 16
                end

                -- 头顶显示文字
                local headNameLb=GetTTFLabel(getlocal("fight_content_null"),gsize)
                headNameLb:setAnchorPoint(ccp(0.5,0.5))
                headNameLb:setPosition(ccp(headNameBg:getContentSize().width/2,headNameBg:getContentSize().height/2))
                headNameLb:setTag(12)
                headNameBg:addChild(headNameLb,1)

                -- 头顶显示将领的时候显示品质星级
                local star = 5
                local px = 0
                local py = 0
                local starSize = 13
                local starSp
                for i=1,star do
                    starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                    starSp:setScale(starSize/starSp:getContentSize().width)
                    px = headNameBg:getContentSize().width/2-starSize/2*(star-1)+starSize*(i-1)
                    py = headNameBg:getContentSize().height
                    starSp:setPosition(ccp(px,py))
                    starSp:setTag(200+i)
                    headNameBg:addChild(starSp,1)
                    starSp:setVisible(false)
                end
            end

            G_changeTroop(self.nullSpTb, tag, cIdx)

            -- 每次切换需要刷新背景
            bgSp:setOpacity(0)
            -- 移除掉之前add的touchSp,准备添加新的舰队或将领
            if bgSp:getChildByTag(2) then
                local sp2=bgSp:getChildByTag(2)
                if sp2 then
                    sp2:removeFromParentAndCleanup(true)
                end
            end

            local hid = heroTb[tag]
            local hVo=heroVoApi:getHeroByHid(hid)
            local productOrder
            if hVo then
                productOrder = hVo.productOrder
            end


            local tankId,tankNum
            if self.tankTb~=nil then
                local tankData =self.tankTb[tag]
                if tankData[1]~=nil and tankData[2]>0 then
                    tankId=tonumber(RemoveFirstChar(tankData[1]))
                    tankNum = tankData[2]
                end
            end

            --显示舰队
            if cIdx==1 then
                --底部将领信息
                local headNameBg = layer:getChildByTag(65760+tag)
                local headNameLb = tolua.cast(headNameBg:getChildByTag(12),"CCLabelTTF")
                if hVo then
                    local heroName=""
                    if heroListCfg[hVo.hid] then
                        heroName=getlocal(heroListCfg[hVo.hid].heroName)
                    end

                    local level=hVo.level or 1
                    local productOrder=hVo.productOrder or 1
                    if heroName and heroName~="" then
                        local heroStr="Lv."..level.." "..heroName
                        heroStr=G_getPointStr(heroStr,bgSp:getContentSize().width,18)
                        headNameLb:setString(heroStr)
                    end
                    local star=productOrder
                    for i=1,star do
                        local starSize=13
                        local starSpace=starSize
                        local starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            local px=headNameBg:getContentSize().width/2-starSpace/2*(star-1)+starSpace*(i-1)
                            local py=headNameBg:getContentSize().height
                            starSp:setPosition(ccp(px,py))
                            starSp:setVisible(true)
                        end
                    end
                else
                    headNameLb:setString(getlocal("fight_content_null"))
                    local starSp
                    for i=1,5 do
                        starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            starSp:setVisible(false)
                        end
                    end
                end

                -- 舰队图像
                if tankId and tankId~=0 then
                    local id=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))

                    local addLayer=CCLayer:create()
                    bgSp:addChild(addLayer)
                    addLayer:setTag(2)

                    --士兵图像
                    local touchSp= CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
                    touchSp:setPosition(ccp(11+touchSp:getContentSize().width*0.5/2,(bgSp:getContentSize().height-40)/2))
                    touchSp:setScale(0.5)
                    touchSp:setTag(9000+cIdx)
                    addLayer:addChild(touchSp,3)

                    
                    local nls = 20
                    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
                        nls = 16
                    end
                    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[id].name),nls,CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    soldiersLbName:setAnchorPoint(ccp(0,0.5))
                    soldiersLbName:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()+touchSp:getContentSize().height*0.5/2-13))
                    addLayer:addChild(soldiersLbName,2)
                    
                    local soldiersLbNum = GetTTFLabel(tankNum,20)
                    soldiersLbNum:setAnchorPoint(ccp(0,0.5))
                    soldiersLbNum:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()-touchSp:getContentSize().height*0.5/2+10))
                    addLayer:addChild(soldiersLbNum,2)

                    bgSp:setOpacity(255)
                end
            elseif cIdx==2 then --显示将领
                --底部将领信息
                local headNameBg = layer:getChildByTag(65760+tag)
                local headNameLb = tolua.cast(headNameBg:getChildByTag(12),"CCLabelTTF")
                if tankId and tankId>0 then
                    local tId=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                    local tankStr=getlocal("item_type_number",{getlocal(tankCfg[tId].name),tankNum})
                    tankStr=G_getPointStr(tankStr,bgSp:getContentSize().width,20)
                    headNameLb:setString(tankStr)
                else
                    headNameLb:setString(getlocal("fight_content_null"))
                end

                -- 隐藏星星
                local starSp
                for i=1,5 do
                    starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                    if starSp then
                        starSp:setVisible(false)
                    end
                end
                if hVo then
                    local addLayer=CCLayer:create();
                    bgSp:addChild(addLayer)
                    addLayer:setTag(2)

                    local spAdd=heroVoApi:getHeroIcon(hid,productOrder)
                    spAdd:setScale(0.45)
                    spAdd:setTag(9000+cIdx)
                    spAdd:setPosition(ccp(20+spAdd:getContentSize().width*0.45/2,(bgSp:getContentSize().height-40)/2))
                    addLayer:addChild(spAdd)

                    local heroNameLb = GetTTFLabelWrap(heroVoApi:getHeroName(hid),G_t6,CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    heroNameLb:setAnchorPoint(ccp(0,0.5))
                    heroNameLb:setPosition(ccp(spAdd:getPositionX()+spAdd:getContentSize().width*0.4/2+8,spAdd:getPositionY()+spAdd:getContentSize().height*0.4/2-13))
                    addLayer:addChild(heroNameLb,2)
                    local color=heroVoApi:getHeroColor(productOrder)
                    heroNameLb:setColor(color)

                    local heroLvLb = GetTTFLabel("LV."..heroVoApi:getHeroByHid(hid).level,20)
                    heroLvLb:setAnchorPoint(ccp(0,0.5))
                    heroLvLb:setPosition(ccp(spAdd:getPositionX()+spAdd:getContentSize().width*0.4/2+10,spAdd:getPositionY()-spAdd:getContentSize().height*0.4/2+10))
                    addLayer:addChild(heroLvLb,2)
                    bgSp:setOpacity(255)
                end
            elseif cIdx==3 then
                local aid=aiTb[tag]
                if aid and aid~=0 then
                    local avo=nil
                    local aidArr=Split(aid,"-")
                    if #aidArr>1 then
                        avo=aiVo:new(aidArr[1], {aidArr[2], aidArr[4], aidArr[3]})
                    else
                        avo=aiTroopsVoApi:getAiVoByAid(aid)
                    end
                    self:addAiTouchSp(bgSp, avo)
                elseif #aiTb>=3 then
                    if self.nullSpTb and self.nullSpTb[tag] then
                        self.nullSpTb[tag]:setOpacity(0)
                    end
                    self:addAiTouchSp(bgSp)
                else
                    bgSp:setOpacity(0)
                end
            end
        end
    end
end

function resourceWarTroopsInfoDialog:addAiTouchSp(parent,aiVo)
    local spA = parent:getChildByTag(2)
    if spA~=nil then
        spA:removeFromParentAndCleanup(true)
        spA=nil
    end
    parent:setOpacity(0)

    if aiVo==nil then
        local addLayer=CCLayer:create();
        parent:addChild(addLayer)
        addLayer:setTag(2)

        local spDelect=CCSprite:createWithSpriteFrameName("ai_lock.png")
        spDelect:setAnchorPoint(ccp(0.5,0.5))
        spDelect:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5-20)
        addLayer:addChild(spDelect,5)

        return
    end

    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    -- 显示背景
    parent:setOpacity(255)

    local pW=G_getW(parent)
    local pH=G_getH(parent)
    local midY=(pH-40)*0.5
    local quality=aiVo.aiCfg.quality
    G_addSp(addLayer, ccp(5,midY), G_iconBgTb[quality], {scale=0.76, anchorCcp=ccp(0,0.5)})
    local siSp=G_addSp(addLayer, ccp(5,midY), aiVo.icon , {scale=0.76, anchorCcp=ccp(0,0.5)})
    -- aiTroopsVoApi:checkIcon(siSp, aiVo.aid)
    
    G_addWrapLb(addLayer, ccp(82, pH-70), aiVo.name, G_getLS(20,16), 165, {fColor=G_ColorAiTb[quality], anchorCcp=ccp(0,0.5), childNum=0})
    G_addLb(addLayer, ccp(82, 20), G_LV()..aiVo.lv, 20, {anchorCcp=ccp(0,0), childNum=2})

    G_addSp(addLayer, ccp(25,midY+20), "ai_redBkg.png" , {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addLb(addLayer, ccp(25,midY+20), aiVo.qhLv, 18, {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3})

    local spDelect=CCSprite:createWithSpriteFrameName("new_troop_remove_item.png")
    spDelect:setAnchorPoint(ccp(1,0))
    spDelect:setPosition(pW, 1)
    addLayer:addChild(spDelect,5)

end

function resourceWarTroopsInfoDialog:close()
    self.bgLayer:removeFromParentAndCleanup(true)
    self:dispose()
end

function resourceWarTroopsInfoDialog:dispose()
    self.bgLayer=nil
    self.closeBtn=nil

    self.tv = nil
    self.tankTb=nil
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=nil
    self.resTb=nil
end
