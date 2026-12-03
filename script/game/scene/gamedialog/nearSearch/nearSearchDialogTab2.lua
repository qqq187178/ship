-- 附近探索的小面板
nearSearchDialogTab2={}

function nearSearchDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.selectFunc = 0
    nc.bottomBgSp = nil

    nc.searchCfg = nil -- 特殊搜索功能配置

    G_ap("public/acYdcz/acYdczImage")
    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function nearSearchDialogTab2:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-50)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.searchCfg = G_clone(nearSearchCfg) 
    -- 如果叛军没开，则移除掉叛军的配置
    if base.isRebelOpen~=1 then
        for k,v in pairs(self.searchCfg.targetFocus) do
            if v.funcId==1 then
                table.remove(self.searchCfg.targetFocus,k)
                do break end
            end
        end
    end

    self:initTableView()
    return self.bgLayer
end

function nearSearchDialogTab2:initTableView()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-50,self.bgLayer:getContentSize().height-173),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(27,105))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- 定位功能
    local function getAnotherNearInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 需要消耗的数量
        local costNum = self:getFuncCostNum()
        if self.selectFunc==0 then
            -- 军团贡献不足
            if self:checkAllianceDonate(costNum)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_alliance_donate_not_enough",{getlocal("sample_prop_name_974")}),28)
                do return end
            end
            local function goToFunc()
                local function findRebelCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.near then
                            local useDonate=allianceMemberVoApi:getUseDonate(playerVoApi:getUid())
                            -- 扣除军团贡献
                            allianceMemberVoApi:setUseDonate(playerVoApi:getUid(),useDonate+costNum)
                            -- 搜索次数+1
                            nearSearchVoApi:setFuncUseCount(self.selectFunc+1,nearSearchVoApi:getFuncUseCount(self.selectFunc+1)+1)
                            if self.parent and self.parent.close then
                                self.parent:close()
                            end
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_allience_focus_success"),28)
                            local x = tonumber(sData.data.near.x)
                            local y = tonumber(sData.data.near.y)
                            -- 定位
                            worldScene:focus(x,y)
                        end
                    end
                end
                socketHelper:findRebelPos(findRebelCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goToFunc,getlocal("dialog_title_prompt"),getlocal("near_allience_donate_prompt",{costNum}),nil,self.layerNum+1)
        else
            local propId = "p"..(3303+self.selectFunc)
            local propNum=bagVoApi:getItemNumId((3303+self.selectFunc)) or 0
            if propNum<costNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("near_alliance_donate_not_enough",{getlocal(propCfg[propId].name)}),28)
                do return end
            end
            bagVoApi:showSearchSmallDialog(self.layerNum+1,propId)
            if self.parent and self.parent.close then
                self.parent:close()
            end
        end
    end

    local function nilFunc( ... )
        
    end
    -- 换一批按钮的背景
    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),nilFunc)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(ccp(self.bgSize.width/2,7))
    self.bgLayer:addChild(requestBtnBg)

    -- 换一批按钮
    local requestBtnItem = GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",getAnotherNearInfo,nil,getlocal("world_scene_location"),25)
    local requestBtn=CCMenu:createWithItem(requestBtnItem)
    requestBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    requestBtn:setAnchorPoint(ccp(0.5,0.5))
    requestBtn:setPosition(ccp(requestBtnBg:getContentSize().width/2,requestBtnBg:getContentSize().height/2+4))
    requestBtnBg:addChild(requestBtn,1)

    self:refreshCostProp(self.selectFunc)
end

-- 显示消耗的道具
function nearSearchDialogTab2:refreshCostProp(idx)

    if self.selectFunc==idx and self.bottomBgSp~=nil then
        do return false end
    end

    self.selectFunc = idx

    local nearCfg = self.searchCfg.targetFocus[idx+1]
    if nearCfg==nil then
        do return false end
    end

    if self.bottomBgSp~=nil then
        self.bottomBgSp:removeFromParentAndCleanup(true)
        self.bottomBgSp = nil
    end

    -- 显示消耗图标背景
    self.bottomBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("near_bar_bg.png",CCRect(24,39,2,2),function()end)
    self.bottomBgSp:setContentSize(CCSizeMake(self.bgSize.width-50,self.bottomBgSp:getContentSize().height))
    self.bottomBgSp:setAnchorPoint(ccp(0.5,0))
    self.bottomBgSp:setPosition(ccp(self.bgSize.width/2,22))
    self.bgLayer:addChild(self.bottomBgSp)

    local posX = self.bottomBgSp:getContentSize().width/2-25

    local fontSize = 30
    if G_getCurChoseLanguage~="cn" and G_getCurChoseLanguage~="tw" then
        fontSize = 25
    end
    -- 消耗文字
    local costLb = GetTTFLabelWrap(getlocal("activity_tankjianianhua_Consume")..":",fontSize,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    costLb:setAnchorPoint(ccp(1,0.5))
    costLb:setPosition(ccp(posX-10,self.bottomBgSp:getContentSize().height/2))
    self.bottomBgSp:addChild(costLb,1)

    local iconScale = 0.6
    -- 道具图片
    local iconSp = CCSprite:createWithSpriteFrameName(nearCfg.cost.icon)
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(ccp(posX,self.bottomBgSp:getContentSize().height/2))
    iconSp:setScale(iconScale)
    self.bottomBgSp:addChild(iconSp,2)

    -- 军团贡献需要加背景
    if nearCfg.funcId==1 then
        local bgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        bgSp:setAnchorPoint(ccp(0.5,0.5))
        bgSp:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2,self.bottomBgSp:getContentSize().height/2))
        bgSp:setScale(iconScale)
        self.bottomBgSp:addChild(bgSp,1)
    end

    local costNum = self:getFuncCostNum()
    -- 消耗数量
    local numLb = GetTTFLabelWrap("x"..costNum,fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    numLb:setAnchorPoint(ccp(0,0.5))
    numLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale+10,self.bottomBgSp:getContentSize().height/2))
    self.bottomBgSp:addChild(numLb,1)

    if nearCfg.funcId==1 then
        if self:checkAllianceDonate(costNum)==false then
            numLb:setColor(G_ColorRed)
        end
    else
        local propNum=bagVoApi:getItemNumId((3302+nearCfg.funcId)) or 0
        -- 不足
        if propNum<costNum then
            numLb:setColor(G_ColorRed)
        end
    end

    -- 叛军海盗天眼活动图标
    if allianceVoApi:checkIsHasAlliance() == true and acYdczVoApi and acYdczVoApi:isEnd() == false then
        local function gotoActiveYdcz()
            if self.parent and self.parent.close then
                self.parent:close()
            end
            if playerVoApi:isRebelBuffActive() == false then
                activityVoApi:showAcitveMainDialog(3,"ydcz")
            else
                rebelVoApi:showMainDialog(3,3)
            end
        end
        rebelVoApi:getRebelBuffSp(self.bottomBgSp,ccp(G_getW(self.bottomBgSp)-55,G_getH(self.bottomBgSp)/2),2,self.layerNum,gotoActiveYdcz,0.48)
    end

    return true
end

-- 获取当前军团贡献是否足够
function nearSearchDialogTab2:checkAllianceDonate(costNum)
    -- 玩家剩余军团贡献
    local donateCount=allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
    -- 不足
    if donateCount<costNum then
        return false
    else
        return true
    end
end

-- 获取此次定位需要消耗道具数量
function nearSearchDialogTab2:getFuncCostNum()
    local nearCfg = self.searchCfg.targetFocus[self.selectFunc+1]
    -- 当前使用第几次
    local useNum = nearSearchVoApi:getFuncUseCount(nearCfg.funcId) + 1
    -- 消耗封顶
    local costMaxNum = #(nearCfg.cost.num)
    if costMaxNum<useNum then
        useNum = costMaxNum
    end
    local costNum = nearCfg.cost.num[useNum]
    return costNum
end

function nearSearchDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.searchCfg.targetFocus
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-50,140)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-50
        local cellHeight = 135

        local capInSet = CCRect(53, 62, 1, 1)
        local function cellClick()
            if self and self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            PlayEffect(audioCfg.mouseClick)
            if self:refreshCostProp(idx)==true then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        -- 判断选中状态
        local bgPicName = "newUI_item_bg.png"
        if self.selectFunc==idx then
            bgPicName = "newUI_item_bg_down.png"
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName(bgPicName,capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority((-(self.layerNum-1)*20-3))
        cell:addChild(backSprie,1)

        -- 定位功能配置
        local nearCfg = self.searchCfg.targetFocus[idx+1]
        if nearCfg then
            local iconPicName = nearCfg.icon
            local funcName = getlocal("near_func_name_"..nearCfg.funcId)
            local funcDesc = getlocal("near_func_desc_"..nearCfg.funcId)
            -- 叛军海盗需要特殊化处理
            if nearCfg.funcId==1 then
                local useNum = nearSearchVoApi:getFuncUseCount(nearCfg.funcId) + 1
                local costMaxNum = #(nearCfg.cost.num)
                if costMaxNum<useNum then
                    useNum = costMaxNum
                end
                local costNum = nearCfg.cost.num[useNum]
                funcDesc = getlocal("near_func_desc_"..nearCfg.funcId,{getlocal("sample_prop_name_974").."x"..costNum})
            end

            local posX = 17
            local posY = cellHeight/2
            local iconSize = 70

            local playerPicBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
            playerPicBg:setAnchorPoint(ccp(0,0.5))
            playerPicBg:setPosition(ccp(posX,posY+2))
            playerPicBg:setScale(0.6)
            backSprie:addChild(playerPicBg,1)

            local playerPic = CCSprite:createWithSpriteFrameName(iconPicName)
            playerPic:setAnchorPoint(ccp(0.5,0.5))
            playerPic:setPosition(ccp(playerPicBg:getContentSize().width/2,playerPicBg:getContentSize().height/2+6))
            playerPic:setScale(1.3)
            playerPicBg:addChild(playerPic,1)

            posX = playerPicBg:getPositionX()+playerPicBg:getContentSize().width*0.6+10

            local fontSize = 23
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end

            -- 名称
            local nameLbl = GetTTFLabelWrap(funcName,fontSize,CCSizeMake(155,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLbl:setAnchorPoint(ccp(0,1))
            nameLbl:setPosition(ccp(posX,cellHeight-10))
            backSprie:addChild(nameLbl,1)

            -- 秒速
            local descLbl = GetTTFLabelWrap(funcDesc,fontSize-2,CCSizeMake(cellWidth-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLbl:setAnchorPoint(ccp(0,0.5))
            descLbl:setPosition(ccp(posX,45))
            backSprie:addChild(descLbl,1)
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

function nearSearchDialogTab2:dispose()

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.searchCfg = nil
    self.bottomBgSp = nil
    self.selectFunc = nil
    self.parent = nil
    self.bgSize = nil
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil

    G_rp("public/acYdcz/acYdczImage")
end

