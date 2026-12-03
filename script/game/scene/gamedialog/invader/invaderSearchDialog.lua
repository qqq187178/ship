-- 国土保卫战中搜索入侵军的小面板
invaderSearchDialog=smallDialog:new()

function invaderSearchDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.searchTimes = nil--搜索次数
    nc.lastSearchGrade = nil--最近一次搜索的入侵军的难度等级
    nc.isCdTime = nil--是否正在冷却时间内
    nc.grayTb = nil
    return nc
end


--layerNum:层次
function invaderSearchDialog:init(layerNum)
    self.layerNum = layerNum
    self.bgSize=CCSizeMake(G_VisibleSizeWidth-20,150)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("invader_search_bg.png",CCRect(24, 24, 2, 2),function()end)
    dialogBg:setContentSize(self.bgSize)
    self.bgLayer=dialogBg

    local maxGrade= invaderVoApi:getMaxGrade()
    local oneSpace = self.bgSize.width/(maxGrade+1)

    local selectedSp = CCSprite:createWithSpriteFrameName("invader_search_selected.png")
    selectedSp:setAnchorPoint(ccp(0.5,0))
    dialogBg:addChild(selectedSp,maxGrade+2)
    selectedSp:setVisible(false)
    
    local function afterSearch()
        if self.searchTimes == nil then
            self.searchTimes = 1
        else
            self.searchTimes = self.searchTimes + 1
        end
        local posX,posY = invaderVoApi:getSearchPos(self.searchTimes)
        if posX == nil or posY == nil then--如果搜索到最大边缘就重新搜索
            self.searchTimes = 1
            posX,posY = invaderVoApi:getSearchPos(self.searchTimes)
        end
        if posX and posY then
            if worldScene then
                worldScene:focus(posX,posY,nil, true)                
                -- worldBaseVoApi:setSearchFlag(true)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_findNull"),30)
        end
    end
    local function gotoSearch(object,fn,tag)
        -- print("~~~~~~~gotoSearch: ", tag)
        PlayEffect(audioCfg.mouseClick)
        if self.isCdTime and self.isCdTime == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_search_error"),30)
            do return end
        end
        if selectedSp:isVisible() == false then
            selectedSp:setVisible(true)
        end
        self:startHideAc()
        local selectedPosX = oneSpace/2 + (tag-1) * oneSpace
        if selectedSp:getPositionX() ~= selectedPosX then
            selectedSp:setPosition(ccp(selectedPosX,10))
        end
        if self.lastSearchGrade == nil or self.lastSearchGrade ~= tag then
            self.lastSearchGrade = tag
            self.searchTimes = nil
            invaderVoApi:searchByGrade(tag-1,afterSearch)
        else
            afterSearch()
        end
    end
    self.grayTb = {}
    for i=1,maxGrade+1 do
        local difficultStr
        local bgPic
        if i == 1 then
            difficultStr = getlocal("local_war_all")
            bgPic = "invader_search_all.png"
        else
            difficultStr = getlocal("invader_difficult")..(i-1)
            bgPic = "accessoryIconBg_"..(i-1)..".png"
        end
        -- 难度
        local difficultLb = GetTTFLabelWrap(difficultStr,G_t5,CCSizeMake(oneSpace,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        difficultLb:setAnchorPoint(ccp(0.5,1))
        difficultLb:setPosition(ccp(oneSpace/2 + (i-1) * oneSpace,self.bgSize.height - 10))
        dialogBg:addChild(difficultLb,2)

        local bgSp = LuaCCSprite:createWithSpriteFrameName(bgPic,gotoSearch)
        bgSp:setScale(0.9)
        bgSp:setAnchorPoint(ccp(0.5,0))
        bgSp:setPosition(ccp(oneSpace/2 + (i-1) * oneSpace,10))
        dialogBg:addChild(bgSp,1)
        bgSp:setTag(i)
        bgSp:setTouchPriority(-(layerNum-1)*20-3)

        local boatSp = CCSprite:createWithSpriteFrameName("invader_boat_"..(i-1)..".png")
        boatSp:setAnchorPoint(ccp(0.5,0.5))
        boatSp:setScale(bgSp:getContentSize().width/boatSp:getContentSize().width)
        bgSp:addChild(boatSp)
        boatSp:setPosition(ccp(bgSp:getContentSize().width/2, bgSp:getContentSize().height/2-10))


        local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
        grayBgSp:setAnchorPoint(ccp(0,0))
        grayBgSp:setContentSize(CCSizeMake(bgSp:getContentSize().width,bgSp:getContentSize().height))
        grayBgSp:setPosition(ccp(0,0))
        grayBgSp:setScaleY(0)
        bgSp:addChild(grayBgSp)
        self.grayTb[i] = grayBgSp
    end


    self.dialogLayer=CCLayer:create()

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

    self.hidePanelX = G_VisibleSizeWidth + 10
    self.panelY = 380

    self.bgLayer=dialogBg
    self.bgLayer:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(self.hidePanelX,self.panelY))
    self.dialogLayer:addChild(self.bgLayer,2)

    local tmpToPos = ccp(10,self.panelY)
    local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
    local cceaseOut=CCEaseOut:create(ccmoveTo,3)
    self.bgLayer:runAction(cceaseOut)

    return self.dialogLayer
end


function invaderSearchDialog:startHideAc()
    if self.grayTb then
        self.isCdTime = true
        local len= SizeOfTable(self.grayTb)
        for i=1,len do
            local grayBgSp = tolua.cast(self.grayTb[i],"LuaCCScale9Sprite")
            grayBgSp:setScaleY(1)
            local toSmall=CCScaleTo:create(1,1,0)
            
            local removeFun
            if i == len then
                local function removeHandler()
                    grayBgSp:stopAllActions()
                    self.isCdTime = nil
                end
                removeFun = CCCallFuncN:create(removeHandler)
            else
                local function removeHandler()
                    grayBgSp:stopAllActions()
                end
                removeFun = CCCallFuncN:create(removeHandler)
            end
            local seq=CCSequence:createWithTwoActions(toSmall,removeFun)
            grayBgSp:runAction(seq) 
        end
    end
end

function invaderSearchDialog:close()
    if self.bgLayer~=nil then
        local tmpToPos = ccp(self.hidePanelX,self.panelY)
        local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        local function removeLayer()--删除添加的层和面板
            self:realClose()
        end
        local removeFunc=CCCallFuncN:create(removeLayer)
        local acArr=CCArray:create()
        acArr:addObject(cceaseOut)
        acArr:addObject(removeFunc)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    else
        self:realClose()
    end
end


function invaderSearchDialog:dispose()
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self.bgSize = nil
    self.layerNum = nil
    self.hidePanelX = nil
    self.panelY = nil
    self.searchTimes = nil
    self.lastSearchGrade = nil
    self.isCdTime = nil
    self.grayTb = nil
    self = nil
end

