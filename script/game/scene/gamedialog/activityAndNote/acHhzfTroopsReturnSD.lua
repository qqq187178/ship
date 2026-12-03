acHhzfTroopsReturnSD = smallDialog:new()

function acHhzfTroopsReturnSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil

    self.thisW=560
    self.thisH=680
	return nc
end

function acHhzfTroopsReturnSD:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end
    self = nil
end

function acHhzfTroopsReturnSD:init(layerNum)
    local function sureFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                FormatItem2(sData.data.reward, nil, true)
                acHhzfVoApi:updateSpecialData(sData.data)
                self:close()
            end
        end
        
        socketHelper:seawar_addtank(requestCallBack)
    end

    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        sureFun()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    -- local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    -- closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    -- dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_troops_return_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    self.returnTb = acHhzfVoApi:getTroopsReturnTb()
    self.cellHeight = 210
    self.oneRowNum = 3
    self.cellNum = SizeOfTable(self.returnTb)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, 470),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv,5)


    local topBkg = G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-60), "ac_hhzf_join_title_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(topBkg, ccp(10, G_getH(topBkg)*0.5), getlocal("ac_hhzf_troops_return_desc"), 20, G_getW(topBkg)-20, {anchorCcp=ccp(0, 0.5), lbType="center",fColor = G_ColorEquipOrange}) 

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 80), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", sureFun, {anchorCcp=ccp(0.5,1), touchNum=3})

end

function acHhzfTroopsReturnSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.thisW, self.cellHeight)
    elseif fn == "tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconHeight = 100
        local iconPosXTb = G_getIconSequencePosx(2,185,self.thisW,self.oneRowNum)
        for k=1,self.oneRowNum do

            local returnInfo = self.returnTb[idx*self.oneRowNum+k]
            if returnInfo then

                local shipKey = tonumber(RemoveFirstChar(returnInfo.key))
                local sx = iconPosXTb[k]-self.thisW*0.5
                
                local sprite = tankVoApi:getFleetPicSp(shipKey,touch,4,true,nil,nil,nil,{showSkill=1,skillX=29,skillY=iconHeight-65})
                sprite:setAnchorPoint(ccp(0.5, 1))
                sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                sprite:setScale(iconHeight/sprite:getContentSize().height)
                sprite:setPosition(sx,self.cellHeight-20)
                cell:addChild(sprite, 2)

                local nw = 168
                local shipNameLb = G_addWrapLb(cell, ccp(sx-nw*0.5, 60), getlocal(tankCfg[shipKey].name), G_getLS(18,16), nw, {anchorCcp=ccp(0, 0.5),lbType="center",fColor=ccc3(101,227,254)})
                local lbBkg=G_addSp(cell, ccp(sx, 18), "ac_hhzf_num_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
                G_addLb(cell, ccp(sx, 18), returnInfo.num, 20, {anchorCcp=ccp(0.5, 0.5)})

                local function showInfoHandler(hd, fn, idx)
                    if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        require "luascript/script/componet/tankInfoDialog"
                        tankInfoDialog:create(nil, shipKey, self.layerNum + 1)
                    end
                end
                local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
                tipItem:setScale(0.85/sprite:getScale())
                tipItem:setAnchorPoint(ccp(0,1))
                tipItem:setPosition(0,sprite:getContentSize().height)
                local tipMenu = CCMenu:createWithItem(tipItem)
                tipMenu:setPosition(0,0)
                tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                sprite:addChild(tipMenu, 5)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end




