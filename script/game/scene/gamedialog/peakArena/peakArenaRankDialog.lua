-- 巅峰竞技场 排行榜
peakArenaRankDialog=commonDialog:new()

function peakArenaRankDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/killRace/killRaceImage.plist")
    spriteController:addTexture("public/killRace/killRaceImage.pvr.ccz")

    return nc
end

function peakArenaRankDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    self:initContent()
end

function peakArenaRankDialog:initContent()

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png",CCRect(63, 63, 2, 2),function()end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,160))
    bottomBg:setAnchorPoint(ccp(0.5,0))
    bottomBg:setPosition(G_VisibleSizeWidth/2,20)
    self.bgLayer:addChild(bottomBg,2)

    local tabTb = {}
    local layerTb = {}
    local selectIdx = 1

    local function tabItemRefresh(tag)
        for k,v in pairs(tabTb) do
            if k==tag then
                v:setEnabled(false)
                local label=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                label:setColor(G_tabTitleColorSelected)
            
                if layerTb[k] then
                    layerTb[k]:setVisible(true)
                    layerTb[k]:setPosition(0,10+bottomBg:getPositionY()+bottomBg:getContentSize().height)
                end
            else
                v:setEnabled(true)
                local label=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                label:setColor(G_tabTitleColorUnselected)
            
                if layerTb[k] then
                    layerTb[k]:setVisible(false)
                    layerTb[k]:setPosition(-9999,-9999)
                end
            end
        end
    end

    local function clickTabHandler(tag)
        PlayEffect(audioCfg.mouseClick)
        if selectIdx~=tag then
            selectIdx = tag
            tabItemRefresh(tag)
        end
    end
    local tabMenu = CCMenu:create()
    tabMenu:setPosition(0,0)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(tabMenu)
    local gradeNum = 5
    local posXTb = G_getIconSequencePosx(2,G_VisibleSizeWidth/gradeNum-10,G_VisibleSizeWidth/2,gradeNum)
    for tabIdx=1,gradeNum do
        
        local tabItem = GetButtonItem("peakArena_rankTab1.png","peakArena_rankTab2.png","peakArena_rankTab2.png",clickTabHandler,30,peakArenaVoApi:getGradeStr(tabIdx,G_getLS(nil,true)),24,31,nil,nil,nil,true)
        tabItem:setAnchorPoint(ccp(0.5,0.5))
        tabItem:setPosition(posXTb[tabIdx],G_VisibleSizeHeight-135)
        tabMenu:addChild(tabItem)
        tabItem:setTag(tabIdx)
        tabTb[tabIdx] = tabItem

        local layerHeight = tabItem:getPositionY()-tabItem:getContentSize().height-bottomBg:getPositionY()-bottomBg:getContentSize().height
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,layerHeight))
        self.bgLayer:addChild(layer)
        if tabIdx==selectIdx then
            tabItem:setEnabled(false)
            layer:setPosition(0,10+bottomBg:getPositionY()+bottomBg:getContentSize().height)
            local label=tolua.cast(tabItem:getChildByTag(31),"CCLabelTTF")
            label:setColor(G_tabTitleColorSelected)
        else
            layer:setPosition(-9999,-9999)
            layer:setVisible(false)
            local label=tolua.cast(tabItem:getChildByTag(31),"CCLabelTTF")
            label:setColor(G_tabTitleColorUnselected)
        end
        layerTb[tabIdx] = layer

        -- 当前段位排行榜数据
        local dataList = peakArenaVoApi:getGradeRankList(tabIdx)
        local cupPosX = G_VisibleSizeWidth/2
        local cupPosY = layerHeight
        for topIdx=1,3 do

            local cupBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_top_"..topIdx..".png",CCRect(113,179,2,2),function()end)
            cupBgSp:setContentSize(CCSizeMake(cupBgSp:getContentSize().width,cupBgSp:getContentSize().height+30))
            cupBgSp:setAnchorPoint(ccp(0.5,1))
            cupBgSp:setPosition(cupPosX,cupPosY)
            layer:addChild(cupBgSp)

            cupPosX = G_VisibleSizeWidth/2 + math.pow(-1,topIdx)*205
            if topIdx==3 then
                cupPosY = cupBgSp:getPositionY()-cupBgSp:getContentSize().height-10
            else
                cupPosY = layerHeight - 10 - topIdx*25
            end

            local rankNameLb=GetTTFLabelWrap(getlocal("serverwar_rank_"..topIdx),G_getLS(22,18),CCSizeMake(cupBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
            rankNameLb:setAnchorPoint(ccp(0.5,1))
            rankNameLb:setPosition(ccp(cupBgSp:getContentSize().width/2,cupBgSp:getContentSize().height-15))
            if topIdx==1 then
                rankNameLb:setColor(ccc3(163,95,15))
            elseif topIdx==2 then
                rankNameLb:setColor(ccc3(53,81,103))
            elseif topIdx==3 then
                rankNameLb:setColor(ccc3(112,55,55))
            end
            cupBgSp:addChild(rankNameLb,1)

            if type(dataList[topIdx])=="table" then
                local cellData = dataList[topIdx]
                local params = {}
                params.headWidth = 90
                params.posX = cupBgSp:getContentSize().width/2+1
                params.posY = cupBgSp:getContentSize().height-105
                params.parent = cupBgSp
                params.pic = cellData[5]
                params.border = cellData[7]==nil and "" or cellData[7]
                params.add = cellData[6]==nil and "" or cellData[6]
                G_addPhotoCommon(params,true)

                local serverNameLb = GetTTFLabelWrap(GetServerNameByID(cellData[2]),G_getLS(20,16,"ja"),CCSizeMake(G_getLS(140,165),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                serverNameLb:setAnchorPoint(ccp(0.5,1))
                serverNameLb:setPosition(cupBgSp:getContentSize().width/2,cupBgSp:getContentSize().height-155)
                cupBgSp:addChild(serverNameLb)

                local userNameLb = GetTTFLabelWrap(cellData[3],G_getLS(20,16,"ja"),CCSizeMake(G_getLS(140,165),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                userNameLb:setAnchorPoint(ccp(0.5,1))
                userNameLb:setPosition(serverNameLb:getPositionX(),serverNameLb:getPositionY()-serverNameLb:getContentSize().height-5)
                cupBgSp:addChild(userNameLb)

                local winTimesLb = GetTTFLabelWrap(getlocal("peakArena_winTimes1")..cellData[4],G_getLS(20,16),CCSizeMake(G_getLS(140,165),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                winTimesLb:setAnchorPoint(ccp(0.5,1))
                winTimesLb:setPosition(serverNameLb:getPositionX(),userNameLb:getPositionY()-userNameLb:getContentSize().height-5)
                cupBgSp:addChild(winTimesLb)
            else
                local questionSp = CCSprite:createWithSpriteFrameName("ladder_unkown.png")
                questionSp:setPosition(cupBgSp:getContentSize().width/2,cupBgSp:getContentSize().height-105)
                cupBgSp:addChild(questionSp)

                local noDataLb = GetTTFLabelWrap(getlocal("ladderRank_noRank"),24,CCSizeMake(cupBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                noDataLb:setAnchorPoint(ccp(0.5,1))
                noDataLb:setPosition(cupBgSp:getContentSize().width/2,cupBgSp:getContentSize().height-200)
                cupBgSp:addChild(noDataLb)
            end

        end

        local cellWidth = layer:getContentSize().width 
        local cellHeight = 50
        local cellNum = peakArenaCfg.main.showRank - 3 -- 减去冠军亚军季军
        local textPosXTb = {80,220,410,560}
        local textWidthTb = {80,200,180,100}

        local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
        headerBg:setAnchorPoint(ccp(0.5,1))
        headerBg:setPosition(cellWidth/2,cupPosY)
        local headerScale = cellWidth/headerBg:getContentSize().width
        headerBg:setScaleX(headerScale)
        layer:addChild(headerBg)

        local headerTextTb = {getlocal("rank"),getlocal("serverwar_server_name"),getlocal("alliance_scene_button_info_name"),getlocal("peakArena_winTimes")}
        for headIdx=1,4 do
            local textLb = GetTTFLabelWrap(headerTextTb[headIdx],G_getLS(20,16),CCSizeMake(textWidthTb[headIdx],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            textLb:setAnchorPoint(ccp(0.5,0.5))
            textLb:setPosition(textPosXTb[headIdx]*(1/headerScale),headerBg:getContentSize().height/2)
            textLb:setScaleX(1/headerScale)
            textLb:setColor(G_subTitleColor)
            headerBg:addChild(textLb)
        end

        cupPosY = cupPosY - headerBg:getContentSize().height - 10

        local listTv
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
                lineSp:setContentSize(CCSizeMake(cellWidth-55,lineSp:getContentSize().height))
                lineSp:setAnchorPoint(ccp(0.5,0))
                lineSp:setPosition(cellWidth/2,0)
                cell:addChild(lineSp)

                local cellIdx = idx+4
                local cellData = dataList[cellIdx]
                local textData = nil
                if type(cellData)=="table" then
                    textData = {cellIdx,GetServerNameByID(cellData[2]),cellData[3],cellData[4]}
                else
                    textData = {cellIdx}
                end
                for textIdx=1,4 do
                    local textLb = GetTTFLabelWrap(textData[textIdx] or getlocal("alliance_scene_info_null"),G_getLS(20,16,"ja"),CCSizeMake(textWidthTb[textIdx],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    textLb:setAnchorPoint(ccp(0.5,0.5))
                    textLb:setPosition(textPosXTb[textIdx],cellHeight/2)
                    cell:addChild(textLb)
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,cupPosY),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,5))
        listTv:setMaxDisToBottomOrTop(80)
        layer:addChild(listTv)
    end

    -- 名称
    local myNameFontLb = GetTTFLabelWrap(getlocal("local_war_history_name",{""}),G_getLS(22,18),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myNameFontLb:setAnchorPoint(ccp(0,0.5))
    myNameFontLb:setPosition(20,bottomBg:getContentSize().height-26)
    myNameFontLb:setColor(G_subTitleColor)
    bottomBg:addChild(myNameFontLb)

    local myNameLb = GetTTFLabelWrap(playerVoApi:getPlayerName(),G_getLS(20,16,"ja"),CCSizeMake(140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myNameLb:setAnchorPoint(ccp(0,0.5))
    myNameLb:setPosition(myNameFontLb:getPositionX()+myNameFontLb:getContentSize().width,myNameFontLb:getPositionY())
    bottomBg:addChild(myNameLb)

    -- 服务器
    local myServerFontLb = GetTTFLabelWrap(getlocal("serverWarLocal_server",{""}),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myServerFontLb:setAnchorPoint(ccp(0,0.5))
    myServerFontLb:setPosition(bottomBg:getContentSize().width/2,myNameFontLb:getPositionY())
    myServerFontLb:setColor(G_subTitleColor)
    bottomBg:addChild(myServerFontLb)

    local myServerLb = GetTTFLabelWrap(GetServerNameByID(base.curZoneID),G_getLS(20,16,"ja"),CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myServerLb:setAnchorPoint(ccp(0,0.5))
    myServerLb:setPosition(myServerFontLb:getPositionX()+myServerFontLb:getContentSize().width,myServerFontLb:getPositionY())
    bottomBg:addChild(myServerLb)

    -- 段位排名
    local myGradeFontLb = GetTTFLabelWrap(getlocal("peakArena_myGrade",{""}),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myGradeFontLb:setAnchorPoint(ccp(0,0.5))
    myGradeFontLb:setPosition(myNameFontLb:getPositionX(),(bottomBg:getContentSize().height-45)/2)
    myGradeFontLb:setColor(G_subTitleColor)
    bottomBg:addChild(myGradeFontLb)

    local myGradeLb = GetTTFLabelWrap(peakArenaVoApi:getGradeAndRank(peakArenaVoApi:getMyGrade(),peakArenaVoApi:getMyRank()),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    myGradeLb:setAnchorPoint(ccp(0,0.5))
    myGradeLb:setPosition(myGradeFontLb:getPositionX()+myGradeFontLb:getContentSize().width,myGradeFontLb:getPositionY())
    bottomBg:addChild(myGradeLb)

    -- 获胜场次
    local winTimesFontLb = GetTTFLabelWrap(getlocal("peakArena_winTimes1"),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    winTimesFontLb:setAnchorPoint(ccp(0,0.5))
    winTimesFontLb:setPosition(bottomBg:getContentSize().width/2,(bottomBg:getContentSize().height-45)/2)
    winTimesFontLb:setColor(G_subTitleColor)
    bottomBg:addChild(winTimesFontLb)

    local winTimesLb = GetTTFLabelWrap(peakArenaVoApi:getMyWinTimes(),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    winTimesLb:setAnchorPoint(ccp(0,0.5))
    winTimesLb:setPosition(winTimesFontLb:getPositionX()+winTimesFontLb:getContentSize().width,winTimesFontLb:getPositionY())
    bottomBg:addChild(winTimesLb)
end

function peakArenaRankDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/killRace/killRaceImage.plist")
    spriteController:removeTexture("public/killRace/killRaceImage.pvr.ccz")

end
