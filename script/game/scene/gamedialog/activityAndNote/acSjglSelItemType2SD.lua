acSjglSelItemType2SD=newSmallDialog:new()

function acSjglSelItemType2SD:new(type,usecallfunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.usecallfunc = usecallfunc
    nc.type = type

	return nc
end

function acSjglSelItemType2SD:disposeOther()

end

function acSjglSelItemType2SD:updateUI()
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acSjglSelItemType2SD:initContent()
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-7)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,0))
    topForbidBg:setPosition(self.dialogWidth/2,self.dialogHeight-50)
    self.bgLayer:addChild(topForbidBg)

    local downForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    downForbidBg:setTouchPriority(-(self.layerNum-1)*20-7)
    downForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    downForbidBg:setVisible(false)
    downForbidBg:setAnchorPoint(ccp(0.5,1))
    downForbidBg:setPosition(self.dialogWidth/2,110)
    self.bgLayer:addChild(downForbidBg)

    -- 确定按钮
    local function confirmFunc()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        local function closefunc()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb4"),30)
            self:closeNew()
        end
        local vo = acSjglVoApi:getAcVo()
        local acCfg = acSjglVoApi:getCfg()

        if self.usecallfunc then
            self:usecallfunc(self.itemKey)
            closefunc()
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 60), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1,touchNum=9})

    self.itemKey = nil
    self.typeTb = {}
    for k, v in pairs(acCfg.speedType) do
        if v ~= self.type then
            table.insert(self.typeTb,v)
        end
    end
    self.tvW = self.dialogWidth
    local len=#self.typeTb
    local cellH=190
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,110), self.layerNum, CCSizeMake(self.tvW, 435), callFun, callFun2, cellH, len, {touchNum = 6})

    -- local leftNum = vo.type1T or 0
    -- G_addLb(self.bgLayer, ccp(self.dialogWidth/2,35), getlocal("ac_sjgl_lb2",{leftNum,acCfg.rtime}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
end

function acSjglSelItemType2SD:tvHandler(cell,idx,cellH)
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    if self.typeTb[idx+1] then
        local type = self.typeTb[idx+1]

        local cellBg = G_addScale9Sp(cell,ccp(self.tvW/2,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(self.tvW-18,cellH-10),{anchorCcp=ccp(0.5,0),childNum=0})
        local titleBg = G_addSp(cellBg,ccp(G_getW(cellBg)/2,G_getH(cellBg)),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(titleBg,getCenterPoint(titleBg),getlocal("ac_sjgl_typeName_"..type),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        local itemTb = FormatItem(acCfg[type],nil,true)
        local itemW = 80
        local posTb = {ccp((self.tvW-18)/2 - 190,95),ccp((self.tvW-18)/2 - 95,95),ccp((self.tvW-18)/2,95),ccp((self.tvW-18)/2 + 95,95),ccp((self.tvW-18)/2 + 190,95),}
        for k, v in pairs(itemTb) do
            local vo = acSjglVoApi:getAcVo()
            local acCfg = acSjglVoApi:getCfg()

            G_addItem(cellBg, self.layerNum, posTb[k], itemW, v, {anchorCcp=ccp(0.5,0.5),isShowNum=false,touchNum=4})

            local itemNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v.key)))
            local numLb=GetTTFLabel(itemNum,20,true)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(posTb[k].x + itemW/2 - 5,posTb[k].y - itemW/2 + 5)
            cellBg:addChild(numLb,3)

            local function check()
                local needNum = 0
                for k, v in pairs(acCfg.assign) do
                    if v.pool == self.type then
                        needNum = v.propnum
                    end
                end
                if itemNum < needNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                    do return end
                end
                if v.key == self.itemKey then
                    self.itemKey = nil
                else
                    self.itemKey = v.key
                end
                self:updateUI()
            end
            local checkPic
            if v.key == self.itemKey then
                checkPic = "acSjgl_checked.png"
            else
                checkPic = "acSjgl_check.png"
            end
            local checkSP=LuaCCSprite:createWithSpriteFrameName(checkPic,check)
            checkSP:setAnchorPoint(ccp(0.5,1))
            checkSP:setPosition(ccp(posTb[k].x,posTb[k].y - itemW/2 - 10))
            cellBg:addChild(checkSP)
            checkSP:setTouchPriority(-(self.layerNum-1)*20-6)
        end
    end
end
-- function acSjglSelItemType2SD:showItem()
--     if self ~= nil and self.rNode ~= nil then
-- 		self.rNode:removeFromParentAndCleanup(true)
-- 		self.rNode = nil
-- 	end

-- 	self.rNode = CCNode:create()
-- 	self.rNode:setPosition(0,0)
-- 	self.bgLayer:addChild(self.rNode,3)

--     local vo = acSjglVoApi:getAcVo()
--     local acCfg = acSjglVoApi:getCfg()

-- end

function acSjglSelItemType2SD:tick()

end