
-- 异星巨兽 巨兽列表小面板
alienMonsterListSD=smallDialog:new()
function alienMonsterListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 560
    nc.dialogHeight = 750

    return nc
end

function alienMonsterListSD:init(layerNum,parent,closeCallBack,targetLv,targetType)

    self.layerNum=layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    self.targetLv = targetLv
    self.targetType = targetType
        
    local function requestCallBack()
        local list = alienMonsterVoApi:getMonsterList()
        if list and SizeOfTable(list)>0 then
            self:initContent()
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alienMonster_prompt5"), 28)
            self:dispose()
        end
    end
    alienMonsterVoApi:requestMonsterList(requestCallBack,self.targetLv,self.targetType)
end

function alienMonsterListSD:initContent()
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(self.dialogLayer:getContentSize().width/2,self.dialogLayer:getContentSize().height/2+70)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        self:close()
    end

    local titleLb=GetTTFLabel(getlocal("alienMonster_searchList"),G_getLS(22,16))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height/2-8))
    dialogBg:addChild(titleLb)

    self:refreshContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienMonsterListSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-50,self.dialogHeight-70))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-52))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)
    
    local listData = alienMonsterVoApi:getMonsterList()
    local function sortByDistance(a,b)
        local ad = self:getDistance(a[2],a[3])
        local bd = self:getDistance(b[2],b[3])
        if ad<bd then
            return true 
        else
            return false
        end
    end
    table.sort(listData,sortByDistance)
    local cellWidth = self.blackBg:getContentSize().width
    local cellHeight = 140
    local cellNum = SizeOfTable(listData)
    local diffX = 8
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

            local index = idx + 1
            local cellData = listData[index]
            if cellData then

                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_item_bg.png",CCRect(53, 62, 1, 1),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight-4))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setPosition(cellWidth/2,cellHeight/2)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(backSprie,1)

                local bgWidth = backSprie:getContentSize().width
                local bgHeight = backSprie:getContentSize().height

                local posX = 17
                local posY = bgHeight/2

                local playerPicBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
                playerPicBg:setAnchorPoint(ccp(0,0.5))
                playerPicBg:setPosition(posX,posY)
                playerPicBg:setScale((bgHeight-20)/playerPicBg:getContentSize().height)
                backSprie:addChild(playerPicBg,1)

                -- 图标
                local iconSp = CCSprite:createWithSpriteFrameName(alienMonsterVoApi:getMonsterPic({name=cellData[1]},2))
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(playerPicBg:getContentSize().width/2,playerPicBg:getContentSize().height/2+5)
                iconSp:setScale(0.82/playerPicBg:getScale())
                playerPicBg:addChild(iconSp,1)

                posX = playerPicBg:getPositionX()+playerPicBg:getContentSize().width*playerPicBg:getScale()+10

                local fontSize = G_getLS(22,16)

                -- 名称
                local nameStr = self.targetType == 1 and alienMonsterVoApi:getMonsterNameStr() or getlocal("activity_kbhs_title")
                local nameLbl = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                nameLbl:setAnchorPoint(ccp(0,1))
                if G_isIOS()==false then
                    nameLbl:setPosition(ccp(posX,bgHeight-7))
                else
                    nameLbl:setPosition(ccp(posX,bgHeight-10))
                end
                backSprie:addChild(nameLbl,1)

                local lvLb = GetTTFLabel(G_LV()..cellData[4],18)
                lvLb:setAnchorPoint(ccp(0.5,0.5))         
                lvLb:setPosition(playerPicBg:getContentSize().width/2,22)
                lvLb:setScale(1/playerPicBg:getScale())
                playerPicBg:addChild(lvLb)

                local landPosX,landPosY = cellData[2],cellData[3]
                -- 坐标
                if landPosX and landPosY then

                    local posY = 15
                    if G_isIOS()==false then
                        posY = 13
                    end

                    -- 坐标
                    local posStr = "("..landPosX..","..landPosY..")"
                    local posLbl = GetTTFLabel(posStr,fontSize)
                    posLbl:setAnchorPoint(ccp(0,0))
                    posLbl:setPosition(ccp(posX,posY))
                    posLbl:setColor(G_ColorYellowTask)
                    backSprie:addChild(posLbl,1)

                    -- 坐标文字   
                    local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
                    posFontLb:setAnchorPoint(ccp(0,0))
                    posFontLb:setPosition(ccp(posX,posLbl:getPositionY()+posLbl:getContentSize().height))
                    backSprie:addChild(posFontLb,1)

                    local distance = self:getDistance(landPosX,landPosY)
                    -- 海里数
                    posLbl = GetTTFLabelWrap(distance..getlocal("main_ui_direction_nautical_mile"),fontSize,CCSizeMake(125,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                    posLbl:setAnchorPoint(ccp(0,0))
                    posLbl:setPosition(ccp(bgWidth/2+20,posY))
                    posLbl:setColor(G_ColorYellowTask)
                    backSprie:addChild(posLbl,1)

                    -- 距离文字 
                    posFontLb = GetTTFLabel(getlocal("near_search_distance"),fontSize)
                    posFontLb:setAnchorPoint(ccp(0,0))
                    posFontLb:setPosition(ccp(bgWidth/2+20,posLbl:getPositionY()+posLbl:getContentSize().height))
                    backSprie:addChild(posFontLb,1)

                    -- 定位按钮
                    local function ssHandler() --搜索
                        if listTv and listTv:getIsScrolled()==true then
                            do
                                return
                            end
                        end
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        self:closeNew()
                        worldScene:focus(landPosX,landPosY)
                    end
                    -- 搜索按钮
                    local ssSprite=GetButtonItem("worldBtnSearch.png","worldBtnSearch_Down.png","worldBtnSearch_Down.png",ssHandler,nil,nil,nil)
                    ssSprite:setAnchorPoint(ccp(1,0))
                    local ssSpriteMenu=CCMenu:createWithItem(ssSprite)
                    ssSpriteMenu:setPosition(ccp(bgWidth-30,posY))
                    ssSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                    backSprie:addChild(ssSpriteMenu,1)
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,self.blackBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,5)
    listTv:setMaxDisToBottomOrTop(80)
    self.blackBg:addChild(listTv)

    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),function()end)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(cellWidth/2,-10)
    self.blackBg:addChild(requestBtnBg)

    local function exchangeHandler()
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
            self:refreshContent()
        end
        alienMonsterVoApi:requestMonsterList(requestCallBack,self.targetLv)
    end
    local exchangeItem=GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",exchangeHandler,nil,getlocal("near_info_get_another"),25)
    exchangeItem:setAnchorPoint(ccp(0.5,0.5))
    exchangeItem:setPosition(cellWidth/2,requestBtnBg:getPositionY()-requestBtnBg:getContentSize().height/2+4)

    local btnMenu=CCMenu:createWithItem(exchangeItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    self.blackBg:addChild(btnMenu)

    local function close()
        self:close()
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(cellWidth/2,self.blackBg:getContentSize().height+15)
    topForbidSp:setVisible(false)
    self.blackBg:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(cellWidth/2,-13)
    bottomForbidSp:setVisible(false)
    self.blackBg:addChild(bottomForbidSp)
end

function alienMonsterListSD:getDistance(landPosX,landPosY)
    -- 计算此海岛距离玩家基地的直线距离海里数
    local playerX = tonumber(playerVoApi:getMapX()) or 0
    local PlayerY = tonumber(playerVoApi:getMapY()) or 0
    landPosX = tonumber(landPosX) or 0
    landPosY = tonumber(landPosY) or 0
    return math.ceil(math.sqrt(math.pow(landPosX-playerX,2)+math.pow(landPosY-PlayerY,2)))
end

function alienMonsterListSD:closeNew()
    if self.closeCallBack then
        self.closeCallBack()
    end
    self:close()
end

function alienMonsterListSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end




