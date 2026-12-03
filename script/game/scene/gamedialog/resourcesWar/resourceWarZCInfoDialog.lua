resourceWarZCInfoDialog={

}

function resourceWarZCInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.closeBtn=nil

    self.tv = nil
    self.slotId=nil
    self.tankTb=nil
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=G_t5
    self.resTb=nil
    return nc;

end

function resourceWarZCInfoDialog:init(layerNum,cellVo,data)
    self.st=data.lt and data.lt[1]
    self.lt=data.lt and data.lt[2]
    local troopsTb=data.report
    self.layerNum=layerNum+1;
    self.cellVo=cellVo
    self.tankTb=troopsTb.fleetInfo
    self.heroTb=troopsTb.heroInfo
    self.nickname=troopsTb.nickname
    self.fc=troopsTb.fc
    self.heroLvTB={}
    if troopsTb.npc then
        local npcCfg=resourceFightCfg.npcList[troopsTb.npc]
        self.tankTb={}
        for k,v in pairs(npcCfg.troops) do
            table.insert(self.tankTb, {v, cellVo.cfg.troopNums})
        end
        self.heroTb=npcCfg.heros
        self.heroLvTB={cellVo.cfg.heroLv, cellVo.cfg.heroLv, cellVo.cfg.heroLv, cellVo.cfg.heroLv, cellVo.cfg.heroLv, cellVo.cfg.heroLv}
        self.fc=cellVo.cfg.fightPower
        self.nickname=getlocal("resourceWar_npc_name"..cellVo.quality)
    else
        if troopsTb.growdetail and troopsTb.growdetail.heroInfo then
            local heroInfo=troopsTb.growdetail.heroInfo
            for k,v in pairs(heroInfo) do
                local heroLv=Split(v,"-")[2]
                table.insert(self.heroLvTB, heroLv)
            end
        end
    end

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
    table.insert(base.commonDialogOpened_WeakTb,self)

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

    -- local function cheFun()
    --     print("che")
    -- end
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 10), getlocal("resourceWar_lb12"), "ac_common_btn15.png", "ac_common_btn16.png", cheFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    
    -- local function gotoFun()
    --     print("goto")
    -- end
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 10), getlocal("resourceWar_lb13"), "ac_common_btn17.png", "ac_common_btn18.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function resourceWarZCInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW,self.thisH-200)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local mapIdx=resourcesWarVoApi:getVo().curMapIdx
        local vo=self.cellVo
        local cellCfg=vo.cfg
        local cellH=self.thisH-200
        local rd=FormatItem(cellCfg.reward)[1]
        local kNameStr=getlocal("resourceWar_res_name", {rd.name})
        local kDescStr=getlocal("resourceWar_res_lb2", {self.nickname})
        if self.st and self.lt then
            rd.num=resourcesWarVoApi:getCurSyNum(self.st, self.lt, base.serverTime, mapIdx, self.cellVo.id)
        else
            rd.num=0
        end

        resourcesWarCellVoApi:getCellSp(cellCfg, cell, ccp(20, cellH-66), ccp(0,0.5))
        G_addLb(cell, ccp(136, cellH-30), kNameStr, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})
        G_addWrapLb(cell, ccp(136, cellH-80), kDescStr, G_getLS(22,18), 460, {anchorCcp=ccp(0,0.5)})
        G_addLb(cell, ccp(136, cellH-110), getlocal("resourceWar_res_lb3", {FormatNumber(self.fc)}), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})

        G_addSp(cell, ccp(self.thisW*0.5, 550), "ac_common_rd_title_bkg2.png", {anchorCcp=ccp(0.5,0.5), scaleX=2, scaleY=0.8})
        G_addLb(cell, ccp(self.thisW*0.5, 550), getlocal("resourceWar_tankInfo_lb3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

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

function resourceWarZCInfoDialog:showHeroOrTankNew(cell,tWidth,tHeight)
    local troopsBg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_content_bg.png",CCRect(10, 10, 1, 1),function ()end)
    troopsBg:setContentSize(CCSizeMake(tWidth-10,480))
    troopsBg:setTag(4534)
    troopsBg:setAnchorPoint(ccp(0.5,1))
    troopsBg:setPosition(ccp(tWidth/2,tHeight))
    cell:addChild(troopsBg)

    local bkgW=G_getW(troopsBg)


    
    self.nullSpTb={}
    self:changeHeroOrTankNew(1,cell,self.layerNum,tHeight)
end


function resourceWarZCInfoDialog:changeHeroOrTankNew(cIdx,layer,layerNum,tHeight)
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
                local tankX = 382-15+60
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

            local hid = self.heroTb[tag]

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
                if hid then
                    local heroName=""
                    if heroListCfg[hid] then
                        heroName=getlocal(heroListCfg[hid].heroName)
                    end

                    local level=self.heroLvTB[tag] or 1
                    -- local productOrder=hVo.productOrder or 1
                    if heroName and heroName~="" then
                        local heroStr="Lv."..level.." "..heroName
                        heroStr=G_getPointStr(heroStr,bgSp:getContentSize().width,18)
                        headNameLb:setString(heroStr)
                    end
                    -- local star=productOrder
                    -- for i=1,star do
                    --     local starSize=13
                    --     local starSpace=starSize
                    --     local starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                    --     if starSp then
                    --         local px=headNameBg:getContentSize().width/2-starSpace/2*(star-1)+starSpace*(i-1)
                    --         local py=headNameBg:getContentSize().height
                    --         starSp:setPosition(ccp(px,py))
                    --         starSp:setVisible(true)
                    --     end
                    -- end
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
            end
        end
    end
end


function resourceWarZCInfoDialog:close()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self:dispose()
    end
end

function resourceWarZCInfoDialog:dispose()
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
