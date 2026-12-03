-- 火焰岛 全体战报
fireLandReportDialog=commonDialog:new()

function fireLandReportDialog:new(reportData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.reportData = reportData

    return nc
end

--设置或修改每个Tab页签
function fireLandReportDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-168)
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-168-25))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self:initContent()
end

function fireLandReportDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick,self.resetVolume)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            if self.layerTb then
                for kk,vv in pairs(self.layerTb) do
                    if kk==idx+1 then
                        vv:setVisible(true)
                        vv:setPositionY(0)
                    else
                        vv:setPositionY(-9999)
                    end
                end
            end
        else
            v:setEnabled(true)
        end
    end

end

function fireLandReportDialog:initContent()

    self.layerTb = {}
    local tabNum = #self.allTabs
    local posXTb = G_getIconSequencePosx(2,G_VisibleSizeWidth/tabNum-10,G_VisibleSizeWidth/2,tabNum)
    for tabIdx=1,tabNum do

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight))
        self.bgLayer:addChild(layer)
        if tabIdx==(self.selectedTabIndex + 1) then
            layer:setPosition(25,0)
        else
            layer:setPosition(25,-9999)
            layer:setVisible(false)
        end
        self.layerTb[tabIdx] = layer

        local cellWidth = layer:getContentSize().width
        local cellHeight = tabIdx==1 and 126 or 270
        local dataList = self.reportData[tabIdx]
        local cellNum = SizeOfTable(dataList)
        -- 显示部队列表
        local function showTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellData = dataList[idx+1]

                local backSprite = CCSprite:createWithSpriteFrameName(tabIdx==1 and "fireLand_personBg.png" or "fireLand_gatherBg.png")
                backSprite:setAnchorPoint(ccp(0.5,0.5))
                backSprite:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(backSprite)

                local bgWidth = backSprite:getContentSize().width
                local bgHeight = backSprite:getContentSize().height
                local startPosX = 25

                local headerType = fireLandVoApi:getReportHeaderType(cellData)

                if tabIdx==1 then

                    local fontColorTb = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorWhite}

                    local dateLb = GetTTFLabelWrap(G_getDateStr(cellData[2]),G_getLS(20,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    dateLb:setAnchorPoint(ccp(0,0.5))
                    dateLb:setPosition(startPosX,bgHeight/4*3-3)
                    dateLb:setColor(fontColorTb[headerType])
                    backSprite:addChild(dateLb)

                    local labelViewPosX = dateLb:getPositionX()+dateLb:getContentSize().width+25
                    local labelViewPosY = 5

                    local contentStr= getlocal("fireLand_reportDesc",{cellData[1],cellData[4][1],cellData[4][2],FormatNumber(cellData[3]),FormatNumber(cellData[8])})
                    local contentLb = GetTTFLabelWrap(contentStr,G_getLS(20,16),CCSizeMake(cellWidth-15-labelViewPosX,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    contentLb:setAnchorPoint(ccp(0,0.5))
                    contentLb:setPosition(labelViewPosX,bgHeight/2)
                    contentLb:setColor(fontColorTb[headerType])
                    backSprite:addChild(contentLb) 

                else

                    local memberData = cellData[1]
                    startPosX = startPosX + 5

                    local headerBg = LuaCCScale9Sprite:createWithSpriteFrameName("fireLand_headerBg"..headerType..".png",CCRect(2, 2, 2, 2),function()end)
                    headerBg:setContentSize(CCSizeMake(bgWidth,50))
                    headerBg:setAnchorPoint(ccp(0.5,1))
                    headerBg:setPosition(bgWidth/2,bgHeight)
                    backSprite:addChild(headerBg)

                    local dateLb = GetTTFLabelWrap(G_getDateStr(cellData[2]),G_getLS(20,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    dateLb:setAnchorPoint(ccp(1,0.5))
                    dateLb:setPosition(bgWidth-15,headerBg:getContentSize().height/2+10)
                    dateLb:setColor(G_PropertyColor19)
                    headerBg:addChild(dateLb)

                    local captainStr = getlocal("fireLand_aGather_captain",{memberData[1][1]}).."  "..getlocal("fireLand_aGather_member",{#memberData,fireLandVoApi:getConfig("massNumLimit")})
                    local captainLb = GetTTFLabelWrap(captainStr,G_getLS(20,16),CCSizeMake(dateLb:getPositionX()-dateLb:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
                    captainLb:setAnchorPoint(ccp(0,0.5))
                    captainLb:setPosition(startPosX,headerBg:getContentSize().height/2)
                    headerBg:addChild(captainLb)

                    local targetStr = getlocal("fireLand_title")..getlocal("collect_scene_loc",{cellData[4][1],cellData[4][2]})
                    local targetLb = GetTTFLabelWrap(getlocal("fireLand_reportTarget",{targetStr}),G_getLS(20,16),CCSizeMake(bgWidth-startPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    targetLb:setAnchorPoint(ccp(0,1))
                    targetLb:setPosition(startPosX,headerBg:getPositionY()-headerBg:getContentSize().height-5)
                    targetLb:setColor(G_ColorRedFlower)
                    backSprite:addChild(targetLb)

                    local hurtLb = GetTTFLabelWrap(getlocal("fireLand_reportHurt",{FormatNumber(cellData[3])}),G_getLS(20,16),CCSizeMake(bgWidth-startPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    hurtLb:setAnchorPoint(ccp(0,1))
                    hurtLb:setPosition(startPosX,targetLb:getPositionY()-targetLb:getContentSize().height-5)
                    hurtLb:setColor(G_ColorRedFlower)
                    backSprite:addChild(hurtLb)

                    local bloodLb = GetTTFLabelWrap(getlocal("fireLand_reportDesc1",{FormatNumber(cellData[7])}),G_getLS(20,16),CCSizeMake(bgWidth-startPosX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    bloodLb:setAnchorPoint(ccp(0,1))
                    bloodLb:setPosition(startPosX,hurtLb:getPositionY()-hurtLb:getContentSize().height-5)
                    bloodLb:setColor(G_ColorRedFlower)
                    backSprite:addChild(bloodLb)

                    local memberPosX = startPosX
                    local memberPosY = bloodLb:getPositionY() - bloodLb:getContentSize().height - 10
                    local iconHeight = 70
                    for k=1,fireLandVoApi:getConfig("massNumLimit") do
                        if memberData and memberData[k] then
                            local memberInfo = memberData[k]
                            local params = {}
                            params.posX = memberPosX+(k-1)*(iconHeight+45)
                            params.posY = memberPosY
                            params.headWidth = iconHeight
                            params.parent = backSprite
                            params.pic = memberInfo[2]
                            params.border = memberInfo[3] or ""
                            params.add = memberInfo[4] or ""
                            unionDrillVoApi:addPhoto(params)

                            local nameLb = GetTTFLabelWrap(memberInfo[1],G_getLS(18,16),CCSizeMake(iconHeight+40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                            nameLb:setAnchorPoint(ccp(0.5,1))
                            nameLb:setPosition(params.posX+params.headWidth/2,params.posY-params.headWidth-5)
                            backSprite:addChild(nameLb)
                            if G_checkIsSameNumber(memberInfo[7],playerVoApi:getUid())==true then
                                nameLb:setColor(G_ColorEquipGreen)
                            end
                        end
                    end
                end

                -- 节点击杀或终结斩杀
                if cellData[5]>0 then
                    local kType = 2
                    if cellData[5]<10000 then
                        kType = 1
                    end
                    local killStr = getlocal("fireLand_killType"..kType)
                    if kType==1 then
                        killStr = killStr .. "x" .. cellData[5]
                    end
                    local killTypeLb = GetTTFLabelWrap(killStr,G_getLS(20,16),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    if kType==2 then
                        killTypeLb:setColor(G_ColorRedFlower)
                    else
                        killTypeLb:setColor(G_ColorEquipOrange)
                    end
                    if tabIdx==1 then
                        killTypeLb:setAnchorPoint(ccp(0,0.5))
                        killTypeLb:setPosition(startPosX,bgHeight/4+3)
                    else
                        killTypeLb:setAnchorPoint(ccp(1,0.5))
                        killTypeLb:setPosition(cellWidth-startPosX,bgHeight-90)
                    end
                    backSprite:addChild(killTypeLb)
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showTvCallBack)
        local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,G_VisibleSizeHeight-175-30),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(0,30)
        listTv:setMaxDisToBottomOrTop(80)
        layer:addChild(listTv)
    end
end

function fireLandReportDialog:initTableView()

end

function fireLandReportDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil 

end
