require "luascript/script/componet/tankInfoDialog"

-- 通用的选择舰队的面板
acHlddpSelectDialog = smallDialog:new()
function acHlddpSelectDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = G_VisibleSizeWidth - 40
    nc.dialogHeight = G_VisibleSizeHeight - 300
    
    nc.myTouchSp = nil -- 当前选中的舰船

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}

    return nc
end

function acHlddpSelectDialog:init(allNumList,layerNum,callBack)
    
    self.layerNum = layerNum
    local selectOkCallBack = callBack
    self.allNumList=allNumList

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("ac_hlddp_lb10"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
    self.bgLayer:addChild(contentBg)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if self.myTouchSp == nil then
            self:close()
            do return end
        end
        local id = self.myTouchSp:getTag()
        local type=tonumber(string.sub(id,1,1))-1
        local num=tonumber(string.sub(id,2))
        print("fff..f.f.......",id,type,num)
        if selectOkCallBack then
            selectOkCallBack(type,num)
        end
        self:close()
    end
    local sureItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", sureHandler, 2, getlocal("ok"), 26)
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth/2, 50)
    sureItem:setScale(0.8)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(sureItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.dialogWidth/2,self.dialogHeight-75)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.dialogWidth/2,125)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function acHlddpSelectDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = 180
    self.cellNum = SizeOfTable(self.allNumList)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 200), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, 125))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acHlddpSelectDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local vo=acHlddpVoApi:getAcVo()

        local function touch(object, name, tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or self.myTouchSp==touchSp then
                    do return end
                end
                self.myTouchSp = touchSp
                
                -- 重置所有
                if self.shipIconTb then
                    for k, v in pairs(self.shipIconTb) do
                        local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                        if selectBorderSp then
                            selectBorderSp:setVisible(false)
                        end
                    end
                end

                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                if selectBorderSp then
                    selectBorderSp:setVisible(true)
                end
            end
        end
        
        local iconHeight = 120
        local iconPosXTb = G_getIconSequencePosx(2,185,self.cellWidth/2,self.oneRowNum)
        for k=1,self.oneRowNum do
            if self.allNumList[idx*self.oneRowNum+k] then
                local type=self.allNumList[idx*self.oneRowNum+k][1]
                local numZ=self.allNumList[idx*self.oneRowNum+k][2]
                local hasNum=type==0 and vo.cred[numZ] or vo.blue[numZ]
                if numZ and hasNum>0 then
                    local sprite = acHlddpVoApi:getSpByNum(numZ,touch,type)
                    sprite:setAnchorPoint(ccp(0.5, 0.5))
                    sprite:setTag((type+1)*10+numZ)
                    sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    sprite:setScale(iconHeight/sprite:getContentSize().height)
                    sprite:setPosition(iconPosXTb[k],self.cellHeight*2/3)
                    cell:addChild(sprite)
                    self.shipIconTb[numZ] = sprite

                    local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
                    selectBorderSp:setPosition(getCenterPoint(sprite))
                    selectBorderSp:setTag(1103)
                    selectBorderSp:setVisible(false)
                    local selScale=(2+sprite:getContentSize().width)/selectBorderSp:getContentSize().width
                    selectBorderSp:setScale(selScale)
                    sprite:addChild(selectBorderSp,1)
                    
                    local soldiersLbNum = GetTTFLabel("x"..hasNum, 22)
                    soldiersLbNum:setAnchorPoint(ccp(0.5, 1))
                    soldiersLbNum:setPosition(sprite:getContentSize().width*0.5,0)
                    sprite:addChild(soldiersLbNum)
                end
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acHlddpSelectDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
end
