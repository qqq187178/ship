-- 附近探索的小面板
nearSearchDialog=smallDialog:new()

function nearSearchDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv = nil   -- tableview
    self.isMoved = false -- tableview是否在移动
    self.layerNum = nil

    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function nearSearchDialog:init(bgSrc,size,inRect,layerNum,title)


    local function nilHandler() 
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,nilHandler)
    self.dialogLayer=CCLayer:create()
    -- dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    self.layerNum = layerNum

    -- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(50)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)

    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+70))
    self.dialogLayer:addChild(self.bgLayer,2)

    local fontSize = 30
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="ja" then
        fontSize = 25
    end
    -- 标题
    if title then
        local titleLb=GetTTFLabel(title,fontSize)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-8))
        dialogBg:addChild(titleLb)
    end

    -- 换一批附近的据点信息
    local function getAnotherNearInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local function refreshCallBack()
            if self.tv then
                self.tv:reloadData()
            end
        end
        nearSearchVoApi:requestNearInfo(refreshCallBack)
    end

    local function nilFunc( ... )
        -- body
    end
    -- 换一批按钮的背景
    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),nilFunc)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(ccp(self.bgSize.width/2,7))
    self.bgLayer:addChild(requestBtnBg)

    -- 换一批按钮
    local requestBtnItem = GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",getAnotherNearInfo,nil,getlocal("near_info_get_another"),25)
    local requestBtn=CCMenu:createWithItem(requestBtnItem)
    requestBtn:setTouchPriority(-(layerNum-1)*20-5)
    requestBtn:setAnchorPoint(ccp(0.5,0.5))
    requestBtn:setPosition(ccp(requestBtnBg:getContentSize().width/2,requestBtnBg:getContentSize().height/2+4))
    requestBtnBg:addChild(requestBtn,1)

    -- -- 上方遮挡
    -- local upForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    -- upForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+100))
    -- upForbidBg:ignoreAnchorPointForPosition(false)
    -- upForbidBg:setAnchorPoint(CCPointMake(0.5,0))
    -- upForbidBg:setOpacity(255)
    -- upForbidBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-85))
    -- upForbidBg:setTouchPriority(-(layerNum-1)*20-4)
    -- self.bgLayer:addChild(upForbidBg,1)

    -- -- 下方遮挡
    -- local bottomForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    -- bottomForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+30))
    -- bottomForbidBg:ignoreAnchorPointForPosition(false)
    -- bottomForbidBg:setAnchorPoint(CCPointMake(0.5,1))
    -- bottomForbidBg:setOpacity(255)
    -- bottomForbidBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,95))
    -- bottomForbidBg:setTouchPriority(-(layerNum-1)*20-4)
    -- self.bgLayer:addChild(bottomForbidBg,1)

    -- 关闭按钮触发事件
    -- local function closeFunc()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     return self:close()
    -- end
    -- -- 关闭按钮
    -- local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",closeFunc,nil,nil,nil);
    -- closeBtnItem:setPosition(ccp(0,0))
    -- closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    -- closeBtn:setPosition(ccp(self.bgSize.width,self.bgSize.height))
    -- self.bgLayer:addChild(closeBtn,1)

    local function requestCallBack()
        -- 初始化tableview
        self:initTableView()
        -- 显示面板
        -- self:show()
    end
    if nearSearchVoApi:getNearCount()<=0 then
        -- 请求附近信息数据
        nearSearchVoApi:requestNearInfo(requestCallBack)
    else
        -- 初始化tableview
        self:initTableView()
        -- 显示面板
        -- self:show()
    end
    return self.dialogLayer
end

function nearSearchDialog:initTableView()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,self.bgLayer:getContentSize().height-90),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(27,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

end

function nearSearchDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return nearSearchVoApi:getNearCount()
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-50,140)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-50
        local cellHeight = 135

        local capInSet = CCRect(53, 62, 1, 1)
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority((-(self.layerNum-1)*20-2))
        cell:addChild(backSprie,1)

        local nearData = nearSearchVoApi:getNearInfoByIndex(idx+1)
        if nearData~=nil then
            -- print("nearData",nearData.type,nearData.name,nearData.level,nearData.x,nearData.y)
            local posX = 17
            local posY = cellHeight/2

            local landType = tonumber(nearData.type)
            if landType==nil then
                return cell
            end

            -- 图标
            local personPhotoName
            local iconSize = 70
            if landType==7 then
                if G_getBHVersion()==2 then
                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
                    personPhotoName = "rebelPicNoBg_banhao.png"
                else
                    personPhotoName = "rebelPicNoBg.png"
                end
            elseif landType==6 then
                personPhotoName = playerVoApi:getNewPicById(nearData.pic)--新版人物头像
            else
                personPhotoName = "world_island_"..landType..".png"
            end

            local playerPicBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
            playerPicBg:setAnchorPoint(ccp(0,0.5))
            playerPicBg:setPosition(ccp(posX,posY+2))
            playerPicBg:setScale(0.6)
            backSprie:addChild(playerPicBg,1)

            local playerPic = CCSprite:createWithSpriteFrameName(personPhotoName)
            playerPic:setAnchorPoint(ccp(0.5,0.5))
            playerPic:setPosition(ccp(playerPicBg:getContentSize().width/2,playerPicBg:getContentSize().height/2+6))
            local playScale = 0.9
            if landType==6 then
                playScale = 120/playerPic:getContentSize().height
            end
            playerPic:setScale(playScale)
            playerPicBg:addChild(playerPic,1)

            posX = playerPicBg:getPositionX()+playerPicBg:getContentSize().width*0.6+10

            local fontSize = 23
            if G_getCurChoseLanguage()=="en" then
                fontSize = 18
            end

            -- 名称
            local nickName = nearData.name
            local nameColor = G_ColorWhite
            if landType==7 then
                nickName = rebelVoApi:getRebelName(tonumber(nearData.level),tonumber(nearData.name))
                nameColor = G_ColorRed
            elseif landType~=6 then
                nickName = getlocal("world_island_"..landType)
            end
            local nameLbl = GetTTFLabelWrap(nickName,fontSize,CCSizeMake(155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            nameLbl:setAnchorPoint(ccp(0,1))
            nameLbl:setColor(nameColor)
            if G_isIOS()==false then
                nameLbl:setPosition(ccp(posX,cellHeight-7))
            else
                nameLbl:setPosition(ccp(posX,cellHeight-10))
            end
            backSprie:addChild(nameLbl,1)

            -- 等级
            local level = nearData.level
            if level then
                level = "Lv."..level
                local lvLb = GetTTFLabel(level,fontSize-2)
                lvLb:setAnchorPoint(ccp(0.5,0))         
                lvLb:setPosition(ccp(playerPicBg:getContentSize().width/2,8))
                playerPicBg:addChild(lvLb,1)
            end

            -- 坐标
            if nearData.x and nearData.y then

                local posY = 15
                if G_isIOS()==false then
                    posY = 13
                end

                -- 坐标
                local posStr = "("..nearData.x..","..nearData.y..")"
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

                -- 计算此海岛距离玩家基地的直线距离海里数
                local playerX = tonumber(playerVoApi:getMapX()) or 0
                local PlayerY = tonumber(playerVoApi:getMapY()) or 0
                nearData.x = tonumber(nearData.x) or 0
                nearData.y = tonumber(nearData.y) or 0
                local distance = math.ceil(math.sqrt(math.pow(nearData.x-playerX,2)+math.pow(nearData.y-PlayerY,2)))
                -- 海里数
                posLbl = GetTTFLabelWrap(distance..getlocal("main_ui_direction_nautical_mile"),fontSize,CCSizeMake(125,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                posLbl:setAnchorPoint(ccp(0,0))
                posLbl:setPosition(ccp(cellWidth/2+20,posY))
                posLbl:setColor(G_ColorYellowTask)
                backSprie:addChild(posLbl,1)

                -- 距离文字 
                posFontLb = GetTTFLabel(getlocal("near_search_distance"),fontSize)
                posFontLb:setAnchorPoint(ccp(0,0))
                posFontLb:setPosition(ccp(cellWidth/2+20,posLbl:getPositionY()+posLbl:getContentSize().height))
                backSprie:addChild(posFontLb,1)

                -- 定位按钮
                local function ssHandler() --搜索
                    if self.tv and self.tv:getIsScrolled()==true then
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
                    self:close()
                    worldScene:focus(nearData.x,nearData.y)
                end
                -- 搜索按钮
                local ssSprite=GetButtonItem("worldBtnSearch.png","worldBtnSearch_Down.png","worldBtnSearch_Down.png",ssHandler,nil,nil,nil)
                ssSprite:setAnchorPoint(ccp(1,0))
                local ssSpriteMenu=CCMenu:createWithItem(ssSprite)
                ssSpriteMenu:setPosition(ccp(cellWidth-30,posY))
                ssSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:addChild(ssSpriteMenu,1)
            end
        end     

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function nearSearchDialog:tick()
end

function nearSearchDialog:dispose()
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil
end

