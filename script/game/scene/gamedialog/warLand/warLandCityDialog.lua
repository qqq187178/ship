
-- 战地孤岛 城建主界面
warLandCityDialog=commonDialog:new()

function warLandCityDialog:new(landData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1
    nc.touchEnable = true
    nc.touchArr = {}
    nc.buildInfoTb = {} -- 存储显示在地图上的建筑信息 （包括：buildSp, nameBgSp, pos, buildKey）

    nc.curMode = 0 -- 0:常规模式 1:摆放模式 2:移动建筑模式
    nc.maxScale = 2
    nc.minScale = 0.8
    nc.mapSize = warLandVoApi:getMapSize()

    nc.landData = landData

    G_ap("public/warLand/warLandImage")
    G_ap("public/warLand/warLandGridImage")
    G_ap("public/warLand/warLandBuildImage")

    return nc
end

function warLandCityDialog:dispose()

    eventDispatcher:removeEventListener("warLand.city.refresh",self.refreshListener)

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/warLand/warLandImage")
    G_rp("public/warLand/warLandGridImage")
    G_rp("public/warLand/warLandBuildImage")

    for i = 1, 4, 1 do
        G_rj("public/warLand/warLand_map_"..warLandVoApi:getMapPicKey().."_"..i..".jpg")
    end
end

function warLandCityDialog:initTableView()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    self.bgLayer:setOpacity(0)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    -- 是否为观看别人
    self.watchFlag = true
    if G_checkIsSameNumber(self.landData.uid, playerVoApi:getUid()) == true then
        self.watchFlag = false
    end

    local function rCallBack()
        self:initContentHandler()
    end
    if self.watchFlag == false then
        local mainBuildKey = "b101"
        if warLandVoApi:getBuildSetUpNum(mainBuildKey) > 0 then -- 已摆放主基地
            rCallBack()
        else
            -- 通知后端 摆放主基地
            warLandVoApi:firstSetUpMainBuild(rCallBack, mainBuildKey)
        end
    else
        rCallBack()
    end
end

function warLandCityDialog:initContentHandler()

    if self:checkCanRefresh() == false then
        do return end
    end

    self:initUI()
    self:initMap()

    self:focus(self.mapSize.width/2+64, self.mapSize.height/2+64)

    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self and self:checkCanRefresh() == true then
            if data then
                if data.selectBuildKey then
                    local buildList = warLandVoApi:getBagList(data.selectBuildKey)
                    self:setUpHandler(buildList, 1)
                    self:createBuildForSetUp(data.selectBuildKey)
                end
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("warLand.city.refresh",refreshListener)
end

function warLandCityDialog:initUI()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.uiLayer) == false then
        do return end
    end

    self.uiLayer = CCLayer:create()
    self.uiLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.uiLayer:setAnchorPoint(ccp(0,0))
    self.uiLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.uiLayer, 10)

    G_addSp(self.uiLayer, ccp(G_SW/2, G_SH), "warLand_topBlack.png", {noTouch=true,anchorCcp=ccp(0.5, 1), childNum=1})

    local boomBgSp = G_addSp(self.uiLayer, ccp(20, G_SH-20), "warLand_boomBg.png", {noTouch=true,anchorCcp=ccp(0, 1), childNum=2})
    
    self.boomNumLb = G_addLb(boomBgSp, ccp(70,G_getH(boomBgSp)/2), getlocal("warLand_boom_value",{warLandVoApi:getBoomValue()}), 19, {anchorCcp=ccp(0,0.5), childNum=1, boldFlag=true})
    
    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            if warLandVoApi:checkCanGood() == false then
                G_showTipsDialog(getlocal("warLand_prompt_2"))
                do return end
            end
            local function goodCallBack()
                if G_isNull(self.goodNumLb) == false then
                    local newNum = tonumber(self.goodNumLb:getString()) + 1
                    self.goodNumLb:setString(tostring(newNum))
                end
            end
            warLandVoApi:requestGood(goodCallBack, self.landData.uid)
        elseif tag == 12 then
            warLandVoApi:showLotteryDialog(self.layerNum+1)
        elseif tag == 13 then
            self:setUpHandler()
        elseif tag == 14 then
            warLandVoApi:shareMyWarLandToChat(self.layerNum+1)
        elseif tag == 15 then
            warLandVoApi:showTotalAttSD(self.layerNum+1,self)
        elseif tag == 16 then
            self:close()
        elseif tag == 17 then
            warLandVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 18 then
            warLandVoApi:showBagDialog(self.layerNum+1)
        elseif tag == 19 then
            tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("warLand_protocol"),{getlocal("warLand_protocol_desc")},nil,G_getLS(20,16))
        end
    end

    -- 点赞
    local btnItem1, btnMenu = G_addBtn(self.uiLayer, self.layerNum, ccp(0, 0), warLandVoApi:getGoodNum(), "warLand_btn_good.png", "warLand_btn_good.png", btnHandler, {useBtn6=true, touchNum=6, childNum=2, textPosType=1, textWidth=100, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11, lbTag=37})
    btnItem1:setPosition(G_SW-50, 320)

    self.goodNumLb = tolua.cast(btnItem1:getChildByTag(37), "CCLabelTTF")

    -- 自己的岛屿才能看到的按钮
    if self.watchFlag == false then

        local propBgSp = G_addSp(self.uiLayer, ccp(G_SW-20, G_SH-54), "warLand_numBg.png", {noTouch=true,anchorCcp=ccp(1, 0.5), childNum=2})

        local propItem = FormatItem(warLandVoApi:getCfg("drawProp"), nil, true)[1]
        G_addItem(propBgSp, self.layerNum, ccp(10, G_getH(propBgSp)/2), 40, propItem, {anchorCcp=ccp(0.5,0.5),touchNum=6,childNum=2,isNoBg=true,isShowNum=false})

        self.propNumLb = G_addWrapLb(propBgSp, ccp(15,G_getH(propBgSp)/2), FormatNumber(warLandVoApi:getPropNum(propItem.key)), 19, 100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        local bottomBgSp = G_addSp(self.uiLayer, ccp(G_SW, 0), "ui22_bottomBg.png", {layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(1, 0), childNum=1})

        -- 建筑摆放
        local btnItem3 = GetButtonItem6("warLand_btn_build.png",btnHandler,getlocal("warLand_setUp"),G_getLS(20,16),37,100,1)
        btnItem3:setPosition(50, G_getPy(btnItem1)-95)
        btnMenu:addChild(btnItem3)
        btnItem3:setTag(13)

        local btnLb3 = tolua.cast(btnItem3:getChildByTag(37), "CCLabelTTF")
        if btnLb3 then
            btnLb3:setPositionY(8)
        end

        -- 分享
        local btnItem4 = GetButtonItem6("warLand_btn_share.png",btnHandler,getlocal("read_email_report_share"),G_getLS(20,16),37,100,1)
        btnItem4:setPosition(G_getPx(btnItem1), G_getPy(btnItem1)-95)
        btnMenu:addChild(btnItem4)
        btnItem4:setTag(14)

        -- 属性总览
        local btnItem5 = GetButtonItem6("warLand_btn_att.png",btnHandler,getlocal("battlebuff_overview"),G_getLS(20,16),37,100,1)
        btnItem5:setPosition(50, G_SH-160)
        btnMenu:addChild(btnItem5)
        btnItem5:setTag(15)

        -- 免责声明
        local btnItem9 = GetButtonItem6("new_info_btn.png",btnHandler)
        btnItem9:setPosition(G_SW-50, G_SH-160)
        btnMenu:addChild(btnItem9)
        btnItem9:setTag(19)

        -- 退出
        local btnItem6 = GetButtonItem6("ui22_btnBg.png",btnHandler)
        btnItem6:setPosition(58, 58)
        btnMenu:addChild(btnItem6)
        btnItem6:setTag(16)

        local btnPortSp = G_addSp(btnItem6, ccp(G_getW(btnItem6)/2-5, G_getH(btnItem6)/2-3), "ui22_btnPort1.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})

        local animate = G_getImageSequenceAnimate("ui22_btnPort", 1, 17, 0.1)
        local fadeOut = CCFadeTo:create(2,100)
        local fadeIn = CCFadeTo:create(2,255)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        acArr:addObject(fadeOut)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        btnPortSp:runAction(CCRepeatForever:create(seq))
        
        -- 排行榜
        local btnItem7 = GetButtonItem6("warLand_btn_rank.png",btnHandler,getlocal("alienMines_rank"),G_getLS(20,16),37,100,1)
        btnItem7:setPosition(170, 45)
        btnMenu:addChild(btnItem7)
        btnItem7:setTag(17)

        local btnLb7 = tolua.cast(btnItem7:getChildByTag(37), "CCLabelTTF")
        if btnLb7 then
            btnLb7:setPositionY(2)
        end

        G_addSp(self.uiLayer, ccp(225, G_getPy(btnItem7)), "ui22_line.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        -- 仓库
        local btnItem8 = GetButtonItem6("warLand_btn_bag.png",btnHandler,getlocal("sample_build_name_10"),G_getLS(20,16),37,100,1)
        btnItem8:setPosition(280, G_getPy(btnItem7))
        btnMenu:addChild(btnItem8)
        btnItem8:setTag(18)

        local btnLb8 = tolua.cast(btnItem8:getChildByTag(37), "CCLabelTTF")
        if btnLb8 then
            btnLb8:setPositionY(2)
        end

        G_addSp(self.uiLayer, ccp(335, G_getPy(btnItem7)), "ui22_line.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        -- 抽奖
        local btnItem2 = GetButtonItem6("warLand_btn_lottery.png",btnHandler,getlocal("warLand_lotteryTitle"),G_getLS(20,16),37,100,1)
        btnItem2:setPosition(390, G_getPy(btnItem7))
        btnMenu:addChild(btnItem2)
        btnItem2:setTag(12)
        
        local btnLb2 = tolua.cast(btnItem2:getChildByTag(37), "CCLabelTTF")
        if btnLb2 then
            btnLb2:setPositionY(2)
        end
    else
        btnItem1:setPositionY(G_getPy(btnItem1) - 80)

        -- 关闭
        local btnItem6 = GetButtonItem6("warLand_btn_exit.png",btnHandler,getlocal("exit"),G_getLS(20,16),37,100,1)
        btnItem6:setPosition(G_SW-50, G_getPy(btnItem1)-95)
        btnMenu:addChild(btnItem6)
        btnItem6:setTag(16)
    end
end

function warLandCityDialog:initMap()

    self.clayer=CCLayer:create()
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-2,false)
    self.clayer:setAnchorPoint(ccp(0,0))
    self.clayer:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.clayer,1)
    
    self.background = G_addScale9Sp(self.clayer, ccp(0, 0), "newUI_bkg6.png", CCRect(9, 9, 2, 2), self.mapSize, {anchorCcp=ccp(0, 0), opacity=0})

    local anchorPointTb = {ccp(1,0),ccp(0,0),ccp(1,1),ccp(0,1)}
    for i = 1, 4, 1 do
        G_addSp_noPlist(self.background, "public/warLand/warLand_map_"..warLandVoApi:getMapPicKey().."_"..i..".jpg", ccp(self.mapSize.width/2, self.mapSize.height/2), {anchorCcp=anchorPointTb[i], childNum=1})
    end

    self:initGrids()
    self:initBuilds()
end

function warLandCityDialog:initGrids()

    if G_isNull(self.clayer) == true then
        do return end
    end

    -- 格子层
    self.gridBatchNode = CCSpriteBatchNode:create("public/warLand/warLandGridImage.pvr.ccz")
    self.background:addChild(self.gridBatchNode,2)

    self.xRange, self.yRange = warLandVoApi:getXyRange()

    self.gridList = {}
    for x=self.xRange[1], self.xRange[2], 1 do
        for y=self.yRange[1], self.yRange[2] do

            local px, py = warLandVoApi:xyToScreenPos(x,y)
            local gridSp = G_addSp(self.gridBatchNode, ccp(px, py), "warLand_grid0.png", {noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=1})

            -- G_addLb(self.background, ccp(px, py), x..","..y, 18, {anchorCcp=ccp(0.5,0.5), childNum=10, boldFlag=true})

            self:setGridSpByXy(x,y,gridSp)
        end
    end

    -- 默认不显示格子
    self.gridBatchNode:setVisible(false)
end

function warLandCityDialog:addBuildNode(buildKey, gridKey)

    if self.buildBatchNode == nil then
        do return end     
    end

    local gridList = warLandVoApi:gridKeyToGridList(gridKey)
    local x, y = warLandVoApi:getScreenPosByGridList(gridList)
    local buildPic, animPic = warLandVoApi:getBuildPic(buildKey, true)
    
    local buildSp = G_addSp(self.buildBatchNode, ccp(x, y), buildPic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=self.mapSize.height-y})

    if animPic ~= nil then

        local buildCfg = warLandVoApi:getBuildCfg(buildKey)
        if buildCfg.t == 2 then
            local action1 = G_getImageSequenceAnimate(animPic, 1, 20, 0.1, true)
            buildSp:runAction(action1)
        else
            local buildAnimSp = G_addSp(buildSp, ccp(G_getW(buildSp)/2, G_getH(buildSp)/2), animPic.."1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            local action1 = G_getImageSequenceAnimate(animPic, 1, 10, 0.15, false)
            local acArr = CCArray:create()
            for kk=10, 1, -1 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(animPic..kk..".png")
                acArr:addObject(frame)
            end
            local animation = CCAnimation:createWithSpriteFrames(acArr)
            animation:setDelayPerUnit(0.15)
            local action2 = CCAnimate:create(animation)
            local seq = G_getActionSequence({action1, CCDelayTime:create(0.2), action2, CCDelayTime:create(0.2)})
            buildAnimSp:runAction(CCRepeatForever:create(seq))
        end
    end

    if self.buildInfoTb[gridKey] == nil then
        self.buildInfoTb[gridKey] = {}
    end

    self.buildInfoTb[gridKey].buildSp = buildSp
    self.buildInfoTb[gridKey].pos = ccp(x, y)
    self.buildInfoTb[gridKey].buildKey = buildKey
    
    self:initBuildInfo(buildKey, gridKey)
    if self.watchFlag ~= true then
        self:initProductInfo(buildKey, gridKey)
    end
end

-- x,y 像素坐标
function warLandCityDialog:initBuilds(buildKey, gridKey)
    
    if G_isNull(self.clayer) == true then
        do return end
    end

    if G_isNull(self.buildBatchNode) == true then
        -- 建筑层
        self.buildBatchNode = CCSpriteBatchNode:create("public/warLand/warLandBuildImage.pvr.ccz")
        self.background:addChild(self.buildBatchNode,3)

        local buildData = warLandVoApi:getBuildData()

        if buildData then
            for k, v in pairs(buildData) do
                self:addBuildNode(v, k)
            end
        end
    else
        if buildKey and gridKey then
            self:addBuildNode(buildKey, gridKey)
        end
    end
end

-- 建筑信息层  名称 等级 点击弹出的按钮层
function warLandCityDialog:initBuildInfo(buildKey, gridKey)
    
    if G_isNull(self.clayer) == true then
        do return end
    end

    if G_isNull(self.buildInfoNode) == true then
        self.buildInfoNode = G_addNode(self.background, ccp(0, 0), {childNum=5})
        self.buildInfoNode:setVisible(false)
    end

    if self.buildInfoTb[gridKey] == nil then
        do return end
    end

    local buildInfo = self.buildInfoTb[gridKey]

    if G_isNull(buildInfo.nameBgSp) == false then
        do return end
    end

    if buildKey and gridKey then

        local xDiff, yDiff = warLandVoApi:getBuildNamePosDiff(buildKey)
        
        local nameBgSp = G_addSp(self.buildInfoNode, ccp(buildInfo.pos.x+xDiff, buildInfo.pos.y+yDiff), "warLand_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local buildCfg = warLandVoApi:getBuildCfg(buildKey)
        local nameStr = warLandVoApi:getBuildNameStr(buildKey)

        if buildCfg.t == 1 then

            nameBgSp:removeFromParentAndCleanup(true)

            nameBgSp = G_addScale9Sp(self.buildInfoNode, ccp(buildInfo.pos.x+xDiff, buildInfo.pos.y+yDiff), "warLand_nameBg.png",CCRect(66, 14, 2, 2), CCSizeMake(133, 45), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            nameStr = getlocal("warLand_nameFormat",{self.landData.name, warLandVoApi:getBuildNameStr(buildKey)})
        end

        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp),G_getH(nameBgSp)/2), nameStr, G_getLS(18,15), 115, {anchorCcp=ccp(1,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        local lvBgSp = G_addSp(nameBgSp, ccp(0, G_getH(nameBgSp)/2), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2,G_getH(lvBgSp)/2), warLandVoApi:getBuildLv(buildKey), 19, G_getW(lvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        self.buildInfoTb[gridKey].nameBgSp = nameBgSp
    end
end

-- 主基地建筑能生产军章
function warLandCityDialog:initProductInfo(buildKey, gridKey)

    if G_isNull(self.clayer) == true then
        do return end
    end

    local cfg = warLandVoApi:getBuildCfg(buildKey)

    if cfg == nil then
        do return end
    end

    if cfg.t ~= 1 then
        do return end
    end

    local bInfo = nil
    if self.buildInfoTb and self.buildInfoTb[gridKey] then
        bInfo = self.buildInfoTb[gridKey]
    end

    if bInfo == nil then
        do return end
    end

    if G_isNull(self.productInfoNode) == false then
        self.productInfoNode:removeFromParentAndCleanup(true)
        self.productInfoNode = nil
    end

    local status, percent = warLandVoApi:getProductStatus()
    if status == 0 then
        self.productStatus = status
        self.productPercent = percent
        do return end
    end

    self.productInfoNode = G_addNode(self.background, bInfo.pos, {childNum=4})

    self.productStatus = status
    self.productPercent = percent

    local yDiff = 110

    local bgPic = status == 2 and "warLand_productBg2.png" or "warLand_productBg1.png"

    if status == 2 then
        G_addSp(self.productInfoNode, ccp(0, yDiff), bgPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    else
        self.productBar = AddProgramTimer(self.productInfoNode,ccp(0, yDiff),111,222,nil,bgPic,"warLand_productBar.png",333,1,1,nil,nil,1)
        self.productBar:setRotation(-90)
        self.productBar:setPercentage(percent*100)
    end

    local propItem = FormatItem(warLandVoApi:getCfg("drawProp"), nil, true)[1]
    G_addSp(self.productInfoNode, ccp(0, yDiff + 5), propItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10, scale=0.5})

    local function clickProductHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.productStatus == 0 then
            do return end
        end
        
        local function rCallBack(reward)
            self:initProductInfo(buildKey, gridKey)
        end
        warLandVoApi:requestReward(rCallBack)
    end
    local touchSp = G_addSp(self.productInfoNode, ccp(0, 100), bgPic, {layerNum=self.layerNum, touchNum=6, callFun=clickProductHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})
    touchSp:setVisible(false)
end

function warLandCityDialog:initBuildModeContent(buildList, defaultIdx)

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.buildListNode) == false then
        self:refreshBuildListTv()
        do return end
    end

    self.buildListNode = G_addNode(self.bgLayer, ccp(-9999, -9999), {childNum=10})
    self.buildListNode:setVisible(false)

    local bgSp = G_addSp(self.buildListNode, ccp(0,0), "warLand_buildListBg.png", {anchorCcp=ccp(0,0), childNum=10, layerNum=self.layerNum, touchNum=4})

    local bgWidth = G_getW(bgSp)
    local bgHeight = G_getH(bgSp)

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            self:setUpHandler()
        end
    end

    local quitBtnItem = G_addBtn(bgSp, self.layerNum, ccp(0, 0), nil, "newUI_closeBtn4.png", "newUI_closeBtn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(1,1), tag=11})
    quitBtnItem:setPosition(bgWidth-8, bgHeight)

    self.buildList = buildList or warLandVoApi:getBagList()
    local cellWidth, cellHeight = 160, bgHeight
    self.buildNum = #self.buildList
    local tvWidth = G_getW(bgSp)
    self.selectIdx = defaultIdx or nil
    local selectSpTb = {}
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.buildNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if self.buildListTv and self.buildListTv:getScrollEnable()==true and self.buildListTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local function clickBuildHandler(p1,p2,tag)
                if checkTvScroll() == false then
                    do return end
                end
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local cellData = self.buildList[tag]
                if cellData then

                    if warLandVoApi:checkBuildLimitNum(cellData.buildKey) == false then
                        G_showTipsDialog(getlocal("warLand_prompt_1"))
                        do return end
                    end

                    if G_isNull(selectSpTb[self.selectIdx]) == false then
                        selectSpTb[self.selectIdx]:setVisible(false)
                    end

                    self.selectIdx = tag

                    if G_isNull(selectSpTb[self.selectIdx]) == false then
                        selectSpTb[self.selectIdx]:setVisible(true)
                    end

                    self:createBuildForSetUp(cellData.buildKey)
                end
            end
            
            local cellIdx = idx + 1
            local cellData = self.buildList[cellIdx]
            if cellData then
                local buildKey = cellData.buildKey
                local cfg = warLandVoApi:getBuildCfg(buildKey)
                if cfg then
                    
                    local cellBgSp = G_addSp(cell, ccp(cellWidth/2,115), "warLand_buildCellBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1, tag=cellIdx, layerNum=self.layerNum, touchNum=5, callFun=clickBuildHandler})

                    selectSpTb[cellIdx] = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, 0), "warLand_buildCellSelect.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
                    
                    if cellIdx == self.selectIdx then
                        selectSpTb[cellIdx]:setVisible(true)
                    else
                        selectSpTb[cellIdx]:setVisible(false)
                    end

                    local buildIconSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, 80), warLandVoApi:getBuildIconPic(buildKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.9})

                    G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, 80), warLandVoApi:getBuildIconBgPic(buildKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0, scale=0.9})

                    local lvBgSp = G_addSp(cellBgSp, ccp(G_getPx(buildIconSp)+30, G_getPy(buildIconSp)-30), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

                    G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2,G_getH(lvBgSp)/2), warLandVoApi:getBuildLv(buildKey), 19, G_getW(lvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                    G_addWrapLb(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)-30), warLandVoApi:getBuildNameStr(buildKey), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                    G_addLb(cellBgSp, ccp(G_getW(cellBgSp)/2, 15), getlocal("aiTroops_lb27",{cellData.num}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_newGoldColor})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    self.buildListTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(tvWidth,bgHeight),nil)
    self.buildListTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.buildListTv:setAnchorPoint(ccp(0,0))
    self.buildListTv:setPosition(0,0)
    self.buildListTv:setMaxDisToBottomOrTop(50)
    bgSp:addChild(self.buildListTv)

end

function warLandCityDialog:refreshBuildListTv()
    if self.buildListTv ~= nil then
        local recordPoint = self.buildListTv:getRecordPoint()
        self.buildListTv:reloadData()
        self.buildListTv:recoverToRecordPoint(recordPoint)
    end
end

-- 摆放模式处理
function warLandCityDialog:setUpHandler(buildList, defaultIdx)
    if self.curMode == 0 then
        self.curMode = 1
        self.gridBatchNode:setVisible(true)

        if G_isNull(self.clayer) == false and self.background then
            self.background:setScale(1)
            self:focus(self.mapSize.width/2+64, self.mapSize.height/2+64)
        end

        if buildList and defaultIdx then
            self.buildList = buildList
            self.buildNum = #self.buildList
            self.selectIdx = defaultIdx
        else
            self.buildList = warLandVoApi:getBagList()
            self.buildNum = #self.buildList
            self.selectIdx = nil
        end

        self:initBuildModeContent(buildList, defaultIdx)

        if G_isNull(self.buildListNode) == false then
            self.buildListNode:setVisible(true)
            self.buildListNode:setPosition(ccp(0,0))
        end

        if G_isNull(self.uiLayer) == false then
            self.uiLayer:setPosition(ccp(-9999, -9999))
            self.uiLayer:setVisible(false)
        end

    elseif self.curMode == 1 then
        self.curMode = 0
        self.gridBatchNode:setVisible(false)

        self:resetTargetBuild()

        if G_isNull(self.buildListNode) == false then
            self.buildListNode:setVisible(false)
            self.buildListNode:setPosition(ccp(-9999,-9999))
        end

        if G_isNull(self.uiLayer) == false then
            self.uiLayer:setPosition(ccp(0, 0))
            self.uiLayer:setVisible(true)
        end
    end
end

-- 移动建筑模式处理
function warLandCityDialog:moveUpHandler(gridKey, cancelFlag)
    if self.curMode == 0 then
        self.curMode = 2
        self.gridBatchNode:setVisible(true)

        local bInfo = self.buildInfoTb[gridKey]

        if bInfo == nil then
            do return end
        end

        if G_isNull(self.clayer) == false and self.background then
            self.background:setScale(1)
            self:focus(bInfo.pos.x, bInfo.pos.y)
        end

        -- 留存数据，取消移动之后用于恢复建筑
        self.deleteData = G_clone(bInfo)
        self.deleteData.gridKey = gridKey

        warLandVoApi:deleteBuildData(gridKey)

        self:deleteBuild(gridKey)

        -- 移除主基地产出图标
        local buildCfg = warLandVoApi:getBuildCfg(bInfo.buildKey)
        if buildCfg and buildCfg.t == 1 then
            if G_isNull(self.productInfoNode) == false then
                self.productInfoNode:removeFromParentAndCleanup(true)
                self.productInfoNode = nil
            end
        end

        self:createBuildForSetUp(bInfo.buildKey, bInfo.pos.x, bInfo.pos.y)

        if G_isNull(self.uiLayer) == false then
            self.uiLayer:setPosition(ccp(-9999, -9999))
            self.uiLayer:setVisible(false)
        end

    elseif self.curMode == 2 then
        self.curMode = 0
        self.gridBatchNode:setVisible(false)

        self:resetTargetBuild()

        if G_isNull(self.uiLayer) == false then
            self.uiLayer:setPosition(ccp(0, 0))
            self.uiLayer:setVisible(true)
        end

        -- 取消移动建筑
        if cancelFlag == true and self.deleteData then
            self:focus(self.deleteData.pos.x, self.deleteData.pos.y)
            warLandVoApi:addBuildData(self.deleteData.gridKey, self.deleteData.buildKey)
            self:addBuildNode(self.deleteData.buildKey, self.deleteData.gridKey)
        end
    end
end

-- 删除建筑
function warLandCityDialog:deleteBuild(gridKey)
    local bInfo = self.buildInfoTb[gridKey]
    if bInfo then
        if G_isNull(bInfo.buildSp) == false then
            bInfo.buildSp:removeFromParentAndCleanup(true)
            bInfo.buildSp = nil
        end

        if G_isNull(bInfo.nameBgSp) == false then
            bInfo.nameBgSp:removeFromParentAndCleanup(true)
            bInfo.nameBgSp = nil
        end

        -- 删除建筑数据
        self.buildInfoTb[gridKey] = nil
    end
end

-- 在建筑层添加一个待摆放的建筑
function warLandCityDialog:createBuildForSetUp(buildKey, x, y)

    if G_isNull(self.clayer) == true then
        do return end
    end

    if self.background == nil then
        do return end
    end

    if G_isNull(self.targetBuildSp) == false then
        self.targetBuildSp:removeFromParentAndCleanup(true)
        self.targetBuildSp = nil
    end

    local pos = self.background:convertToNodeSpace(ccp(G_SW/2, G_SH/2))
    if x and y then
        pos = ccp(x, y)
    end

    local buildSp = G_addSp(self.background, ccp(pos.x, pos.y), warLandVoApi:getBuildPic(buildKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
    self.targetBuildSp = buildSp
    self.targetBuildKey = buildKey

    local arrowSpPos = warLandVoApi:getBuildArrowWidth(buildKey)
    -- 增加四个方向的箭头
    for i = 1, 4, 1 do
        local arrowSp = G_addSp(buildSp, ccp(G_getW(buildSp)/2+arrowSpPos[i][1], G_getH(buildSp)/2+arrowSpPos[i][2]), "warLand_arrow_"..((i-1)%2+1)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1})

        if i == 3 then
            arrowSp:setScaleX(-1)
            arrowSp:setScaleY(-1)
        elseif i == 4 then
            arrowSp:setScaleX(-1)
            arrowSp:setScaleY(-1)
        end
    end

    local function operateHandler(p1,p2,tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if tag == 11 then
            -- 移动建筑模式，如果位置没改变，则不走后端逻辑
            if self.curMode == 2 and self.deleteData then
                local gridKey = warLandVoApi:getBuildGridKey(self.touchGrids)
                if G_checkIsSameString(self.deleteData.gridKey, gridKey) == true then
                    self:moveUpHandler(nil, true)
                    do return end
                end
            end

            local function setUpCallBack(retCode)
                if retCode ~= 0 then
                    G_showTipsDialog(getlocal("warLand_setUpTip_"..retCode), 28, self.layerNum+2)
                    do return end
                end
                local gridKey = warLandVoApi:getBuildGridKey(self.touchGrids)
                local buildKey = self.targetBuildKey
                self:resetTargetBuild()
                self:initBuilds(buildKey, gridKey)
                if self.curMode == 2 then
                    self:moveUpHandler()
                elseif self.curMode == 1 then
                    self.selectIdx = nil
                    self.buildList = warLandVoApi:getBagList()
                    self:refreshBuildListTv()
                end
            end
            local oldGridKey = self.curMode == 2 and self.deleteData.gridKey or nil
            warLandVoApi:buildSetUpHandler(self.targetBuildKey, self.touchGrids, setUpCallBack, oldGridKey)
        elseif tag == 12 then
            if self.curMode == 1 then
                self.selectIdx = nil
                self:refreshBuildListTv()
                self:resetTargetBuild()
            elseif self.curMode == 2 then
                self:moveUpHandler(nil, true)
            end
        end
    end

    local btnPosTb = warLandVoApi:getBuildOkAndCancelBtnPos(buildKey)

    local okSp = G_addTouchSprite(buildSp, ccp(G_getW(buildSp)/2+btnPosTb[1][1], G_getH(buildSp)/2+btnPosTb[1][2]), "warLand_btn_ok.png", {layerNum=self.layerNum, touchNum=3, callFun=operateHandler, anchorCcp=ccp(0.5,1), childNum=1, tag=11})

    local cancelSp = G_addTouchSprite(buildSp, ccp(G_getW(buildSp)/2+btnPosTb[2][1], G_getH(buildSp)/2+btnPosTb[2][2]), "warLand_btn_cancel.png", {layerNum=self.layerNum, touchNum=3, callFun=operateHandler, anchorCcp=ccp(0.5,1), childNum=1, tag=12})
    
    self:buildOccupyGridHandler(pos, self.targetBuildKey)
end

function warLandCityDialog:resetTargetBuild()
    
    if G_isNull(self.targetBuildSp) == false then
        self.targetBuildSp:removeFromParentAndCleanup(true)
        self.targetBuildSp = nil
    end

    self.targetBuildKey = nil

    if self.touchGrids then
        for k, v in pairs(self.touchGrids) do
            if G_isNull(v.sp) == false then
                G_changeSprite(v.sp, "warLand_grid0.png")
            end
        end
        self.touchGrids = nil
    end

end

function warLandCityDialog:setGridSpByXy(x,y,gridSp)
    if self.gridList then
        local posId = warLandVoApi:xyToNumber(x, y)
        -- print("设置格子：", posId,x,y)
        self.gridList[tostring(posId)] = gridSp
    end
end

function warLandCityDialog:getGridSpByXy(x,y)
    if self.gridList then
        local posId = warLandVoApi:xyToNumber(x, y)
        -- print("获取格子：", posId,x,y)
        return self.gridList[tostring(posId)]
    end
end

-- 获取建筑占用的所有格子
function warLandCityDialog:buildOccupyGridHandler(pos, buildKey)

    local nearList = warLandVoApi:getBuildOccupyGrids(pos, buildKey)

    if self.touchGrids then
        for k, v in pairs(self.touchGrids) do
            if G_isNull(v.sp) == false then
                G_changeSprite(v.sp, "warLand_grid0.png")
            end
        end
    end

    self.touchGrids = {}
    -- 3. 遍历使用
    for k, v in ipairs(nearList) do
        local x = v.x
        local y = v.y
        -- 这里可以做：高亮、判断是否在地图内、能否建造
        local gridSp = self:getGridSpByXy(x,y)
        if gridSp then
            local vo = {}
            vo.sp = gridSp
            vo.x = x
            vo.y = y
            vo.gridId = warLandVoApi:xyToNumber(x, y)
            vo.status = warLandVoApi:checkGridCanSetUp(x, y) == true and 0 or 1 -- 0=空(可建造) 1=占用
            G_changeSprite(gridSp, "warLand_grid"..(vo.status+1)..".png")
            table.insert(self.touchGrids, vo)
        end
    end
end

function warLandCityDialog:clickBuildHander(buildKey,gridKey)

    if self.watchFlag == true then
        do return end
    end

    if G_isNull(self.clayer) == true then
        do return end
    end

    local bInfo = self.buildInfoTb[gridKey]

    if bInfo then

        local viewNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=9})
        
        local function exitViewHandler()
            if G_isNull(viewNode) == false then
                viewNode:removeFromParentAndCleanup(true)
                viewNode = nil
            end
        end

        -- 点击空白区域关闭
        local function closeHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            exitViewHandler()
        end

        G_addScale9Sp(viewNode, ccp(0, 0), "BlackBg.png",CCRect(2, 2, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=8, layerNum=self.layerNum, touchNum=7, callFun=closeHandler, opacity=0})

        local pos = self.background:convertToWorldSpace(bInfo.pos)
        pos = self.bgLayer:convertToNodeSpace(pos)
        
        local xDiff, yDiff = warLandVoApi:getBuildNamePosDiff(buildKey)
        
        local nameBgSp = G_addSp(viewNode, ccp(pos.x+xDiff, pos.y+yDiff), "warLand_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)-10,G_getH(nameBgSp)/2), warLandVoApi:getBuildNameStr(buildKey), G_getLS(19,15), 100, {anchorCcp=ccp(1,0.5), childNum=1, lbType="center", lbTypeV="center"})

        local lvBgSp = G_addSp(nameBgSp, ccp(0, G_getH(nameBgSp)/2), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2,G_getH(lvBgSp)/2), warLandVoApi:getBuildLv(buildKey), 19, G_getW(lvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        local xDiff2, yDiff2 = warLandVoApi:getBuildOperatePosDiff(buildKey)
        local operateBgSp = G_addSp(viewNode, ccp(pos.x+xDiff2, pos.y+yDiff2), "warLand_operateBg.png", {layerNum=self.layerNum, touchNum=8, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local btnMenu = CCMenu:create()
        btnMenu:setPosition(0, 0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-9)
        operateBgSp:addChild(btnMenu, 1)

        local function clickOperateHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            exitViewHandler()

            if tag == 11 then -- 详情
                warLandVoApi:showBuildDetailSD(self.layerNum+1,self,1,buildKey)
            elseif tag == 12 then -- 移动
                self:moveUpHandler(gridKey)
            elseif tag == 13 then -- 回收
                local buildCfg = warLandVoApi:getBuildCfg(buildKey)
                if buildCfg.t == 1 then
                    G_showTipsDialog(getlocal("warLand_prompt_3"))
                    do return end
                end
                local function rCallBack()
                    self:deleteBuild(gridKey)
                end
                warLandVoApi:requestRecover(rCallBack, gridKey)
            elseif tag == 14 then -- 升级
                local function levelUpCallBack(newBuildKey)
                    self:deleteBuild(gridKey)
                    self:addBuildNode(newBuildKey, gridKey)
                end
                warLandVoApi:showBuildDetailSD(self.layerNum+1,self,2,buildKey,gridKey,nil,levelUpCallBack)
            end
        end

        local btnInfoTb, btnPosTb = warLandVoApi:getBuildOperateBtnInfo(buildKey)
        for k, v in pairs(btnInfoTb) do
            local btnItem = GetButtonItem6("warLand_btn_"..v..".png", clickOperateHandler)
            btnItem:setPosition(btnPosTb[k])
            btnMenu:addChild(btnItem)
            btnItem:setTag(10 + v)
        end
    end

end

function warLandCityDialog:touchMoveStartHandler()
    if G_isNull(self.buildInfoNode) == false then
        self.buildInfoNode:setVisible(true)
    end
end

function warLandCityDialog:touchMoveEndHandler()
    if G_isNull(self.buildInfoNode) == false then
        self.buildInfoNode:setVisible(false)
    end
end

function warLandCityDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 then
            return 0
        end
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        self.touchBuild = false
        self.touchBuildData = nil
        if self.curMode == 0 then -- 常规模式才可以缩放地图
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        else
            if G_isNull(self.targetBuildSp) == false and G_isNull(self.targetBuildSp:getParent()) == false then
                local tPos = ccp(G_getPx(self.targetBuildSp),G_getPy(self.targetBuildSp))
                tPos = self.targetBuildSp:getParent():convertToWorldSpace(tPos)
                tPos = self.bgLayer:convertToNodeSpace(tPos)
                local tRect = CCRectMake(tPos.x-G_getW(self.targetBuildSp)/2, tPos.y-G_getH(self.targetBuildSp)/2, G_getW(self.targetBuildSp), G_getH(self.targetBuildSp))
                if tRect:containsPoint(ccp(self.firstOldPos.x, self.firstOldPos.y))==true then -- 点击的是待摆放的建筑
                    self.touchBuild = true
                    if self.touchGrids == nil then
                        self.touchGrids = {}
                    end
                end
            end
            -- print("拖拽建筑 ==== ",self.touchBuild)
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        if self.multTouch==true and self.secondOldPos ~= nil and self.curMode == 0 then --双点触摸
            self.zoomMidPosForBackground=self.background:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
            self.zoomMidPosForLayer=ccpMidpoint(self.firstOldPos,self.secondOldPos)
            local beforeZoomDis=ccpDistance(self.firstOldPos,self.secondOldPos)
            local pIndex=0
            local curFirstPos
            local curSecondPos
            for k,v in pairs(self.touchArr) do
                if v==touch then
                    if pIndex==0 then
                        curFirstPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    else 
                        curSecondPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                    end
                    do break end
                end
                pIndex=pIndex+1
            end
            local afterZoomDis
            if curFirstPos~=nil then
                afterZoomDis=ccpDistance(curFirstPos,self.secondOldPos)
                self.firstOldPos=curFirstPos
            elseif curSecondPos~=nil then
                afterZoomDis=ccpDistance(self.firstOldPos,curSecondPos)
                self.secondOldPos=curSecondPos
            end
            local subDis=0
            local sl=1
            if afterZoomDis==nil or beforeZoomDis==nil then
                afterZoomDis=0
                beforeZoomDis=0
            end
            if afterZoomDis>beforeZoomDis then --放大
                subDis=afterZoomDis-beforeZoomDis  
                sl=(subDis/200)*0.2
                self.background:setScale(math.min(self.maxScale,sl+self.background:getScale()))
            else --缩小
                subDis=afterZoomDis-beforeZoomDis  
                sl=(subDis/200)*0.2
                self.background:setScale(math.max(self.minScale,sl+self.background:getScale()))   
            end
            local newPosForBackgroundToLayer=self.background:convertToWorldSpace(self.zoomMidPosForBackground)
            local newAddPos=ccpSub(newPosForBackgroundToLayer,self.zoomMidPosForLayer)
            local newClayerPos=ccpSub(ccp(self.clayer:getPosition()),newAddPos)
            self.clayer:setPosition(newClayerPos)
            self:checkBound()
        else --单点触摸
            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if ((math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<5) then
                self.isMoved=false
                do return end
            end
            self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
            if self.touchBuild == true and G_isNull(self.targetBuildSp) == false then
                local tmpPos=ccpAdd(ccp(self.targetBuildSp:getPosition()),moveDisPos)
                self.targetBuildSp:setPosition(tmpPos)
                self:buildOccupyGridHandler(tmpPos, self.targetBuildKey)
            else
                local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
                self.clayer:setPosition(tmpPos)
                self:checkBound()
            end
            self.firstOldPos=curPos
            self.isMoving=true
            self:touchMoveStartHandler()
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        if self.touchArr[touch]~=nil then
            self.touchArr[touch]=nil
            local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr) > 1 then
                self.multTouch = true
            else
                self.multTouch = false
            end
        end
        if self.isMoving==true then
            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            if self.touchBuild == false then
                tmpToPos=self:checkBound(tmpToPos)
                local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
                local cceaseOut=CCEaseOut:create(ccmoveTo,3)
                self.clayer:runAction(cceaseOut)
            end
        else
            if self.curMode == 0 then
                local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
                local moveDisPos=ccpSub(curPos,self.firstOldPos)
                local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
                -- 判断是否点击建筑
                if ((math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<20) then
                    local tPos = ccp(self.lastTouchDownPoint.x,self.lastTouchDownPoint.y)
                    tPos = self.background:convertToNodeSpace(tPos)
                    local buildKey, gridKey = warLandVoApi:checkScreendPosHasBuild(tPos.x,tPos.y)
                    if buildKey and gridKey then
                        self:clickBuildHander(buildKey,gridKey)
                    end
                end
            end
        end
        self:touchMoveEndHandler()
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function warLandCityDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
    elseif tmpPos.x<G_SW - self.mapSize.width*self.background:getScale() then
        tmpPos.x=G_SW - self.mapSize.width*self.background:getScale()
    end
    local yDiff = self.watchFlag == true and 0 or 86
    if tmpPos.y>=yDiff then
        tmpPos.y=yDiff
    elseif tmpPos.y<G_SH-self.mapSize.height*self.background:getScale() then
        tmpPos.y=G_SH-self.mapSize.height*self.background:getScale()
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

function warLandCityDialog:focus(x,y)
    if G_isNull(self.clayer) == false then
        self.clayer:setPosition(G_SW/2-x,86+G_SH/2-y)
        self:checkBound()
    end
end

function warLandCityDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.clayer) == true then
        do return end
    end

    if self.watchFlag == true then
        do return end
    end

    if G_isNull(self.boomNumLb) == false then
        self.boomNumLb:setString(getlocal("warLand_boom_value",{warLandVoApi:getBoomValue()}))
    end

    if G_isNull(self.propNumLb) == false then
        local propItem = FormatItem(warLandVoApi:getCfg("drawProp"), nil, true)[1]
        self.propNumLb:setString(FormatNumber(warLandVoApi:getPropNum(propItem.key)))
    end

    if self.pauseTick == true then
        do return end
    end

    local status, percent = warLandVoApi:getProductStatus()
    -- 状态变化了
    if status ~= self.productStatus then
        self.pauseTick = true
        local buildKey, gridKey = warLandVoApi:getMainBuildKeyAndGridKey()
        self:initProductInfo(buildKey, gridKey)
        self.pauseTick = nil
    else
        -- 状态没变，进度变化了
        if percent ~= self.productPercent then
            if G_isNull(self.productBar) == false then
                self.productBar:setPercentage(percent * 100)

                self.productStatus = status
                self.productPercent = percent
            end
        end
    end
end