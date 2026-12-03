acSjglSelItemType1SD=newSmallDialog:new()

function acSjglSelItemType1SD:new(usecallfunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.usecallfunc = usecallfunc

	return nc
end

function acSjglSelItemType1SD:disposeOther()

end

function acSjglSelItemType1SD:getCostGem()
    local result = 0
    if self.itemTb then
        local acCfg = acSjglVoApi:getCfg()
        local temp = {}
        for k, v in pairs(acCfg.random) do
            temp[v.useTimeDecrease] = v.coin
        end
        for k, v in pairs(self.itemTb) do
            if propCfg[k] and propCfg[k].useTimeDecrease then
                result = result + v * temp[propCfg[k].useTimeDecrease]
            end
        end
    end
    return result
end

function acSjglSelItemType1SD:updateUI()
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        local costGem = self:getCostGem()
        self.costGem:setString(costGem)
    end
end

function acSjglSelItemType1SD:initContent()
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
    downForbidBg:setPosition(self.dialogWidth/2,160)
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

        local function closefunc(data)
            if self.usecallfunc then
                self:usecallfunc(data)
            end
            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),30)
            self:closeNew()
        end
        local vo = acSjglVoApi:getAcVo()
        local acCfg = acSjglVoApi:getCfg()

        local costGem = self:getCostGem()
        if costGem > 0 then
            local function sureFunc()
                acSjglVoApi:rConver(costGem,self.itemTb,closefunc)
            end
            if playerVoApi:getGems()>=costGem then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("ac_sjgl_lb5",{costGem}),nil,self.layerNum+1)
            else
                local function buyGems()
                    if G_checkClickEnable()==false then
                        do return end
                    end
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                local ca = costGem-playerVoApi:getGems()
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costGem,playerVoApi:getGems(),ca}),nil,self.layerNum+1)
            end
        else
            self:closeNew()
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 75), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1,touchNum=9})

    self.itemTb = {}
    self.tvW = self.dialogWidth
    local len=#acCfg.speedType
    local cellH=380
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,160), self.layerNum, CCSizeMake(self.tvW, 545), callFun, callFun2, cellH, len, {touchNum = 6})

    local leftNum = vo.type1T or 0
    G_addLb(self.bgLayer, ccp(self.dialogWidth/2,35), getlocal("ac_sjgl_lb2",{leftNum,acCfg.rtime}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    self.costGem = G_addLb(self.bgLayer, ccp(self.dialogWidth/2+15,115), 0, 20, {anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.costGem,ccp(0,G_getH(self.costGem)/2),"IconGold.png",{anchorCcp=ccp(1,0.5)})
end

function acSjglSelItemType1SD:tvHandler(cell,idx,cellH)
    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()
    if acCfg.speedType[idx+1] then
        local type = acCfg.speedType[idx+1]

        local cellBg = G_addScale9Sp(cell,ccp(self.tvW/2,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(self.tvW-18,cellH-10),{anchorCcp=ccp(0.5,0),childNum=0})
        local titleBg = G_addSp(cellBg,ccp(G_getW(cellBg)/2,G_getH(cellBg)),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(titleBg,getCenterPoint(titleBg),getlocal("ac_sjgl_typeName_"..type),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

        local itemTb = FormatItem(acCfg[type],nil,true)
        local itemW = 90
        local posTb = {ccp((self.tvW-18)/2-150,260),ccp((self.tvW-18)/2,260),ccp((self.tvW-18)/2+150,260),ccp((self.tvW-18)/2-75,110),ccp((self.tvW-18)/2+75,110),}
        for k, v in pairs(itemTb) do
            local vo = acSjglVoApi:getAcVo()
            local acCfg = acSjglVoApi:getCfg()

            G_addItem(cellBg, self.layerNum, posTb[k], itemW, v, {anchorCcp=ccp(0.5,0.5),isShowNum=false,touchNum=4})

            local itemNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v.key)))
            local totalNum = 0
            for k, v in pairs(self.itemTb) do
                totalNum = totalNum + v
            end
            local leftNum = acCfg.rtime - (vo.type1T or 0) - totalNum + (self.itemTb[v.key] or 0)
            local maxNum = math.min(itemNum,leftNum)
            local curNum = (self.itemTb[v.key] or 0)

            local numLb=GetTTFLabel(curNum.."/"..maxNum,18)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(posTb[k].x,posTb[k].y-65)
            cellBg:addChild(numLb,3)

            local function setNum(num)
                if num >= 0 and num <= maxNum then
                    curNum = num
                    self.itemTb[v.key] = num
                    if num == 0 then
                        self.itemTb[v.key] = nil
                    end
                    self:updateUI()
                end
            end
            local function touchNumBg(object,name,tag)
                if maxNum > 0 then
                  local numLen = string.len(maxNum)
                  smallDialog:showSetNumDialog("newUI_bkg2.png", CCSizeMake(550,400),CCRect(268, 50, 2, 1),true,self.layerNum+1,numLen,setNum,getlocal("youhua_propNum"),getlocal("youhua_setPropNum"))
                end
            end

            local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
            numBg:setAnchorPoint(ccp(0.5,0.5))
            numBg:setTouchPriority(-(self.layerNum-1)*20-4)
            numBg:setPosition(posTb[k].x,posTb[k].y-65)
            numBg:setScale(0.8)
            cellBg:addChild(numBg)
            
            
            
            local function touchAdd()
                if newGuidMgr:isNewGuiding() then --新手引导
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
                setNum(curNum+1)
            end
            
            local function touchMinus()
                if newGuidMgr:isNewGuiding() then --新手引导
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
                setNum(curNum-1)
            end
            
            local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
            addSp:setAnchorPoint(ccp(0,0.5))
            addSp:setPosition(ccp(G_getW(numBg)-5,G_getH(numBg)/2))
            numBg:addChild(addSp)
            addSp:setTouchPriority(-(self.layerNum-1)*20-6)
            
            local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
            minusSp:setAnchorPoint(ccp(1,0.5))
            minusSp:setPosition(ccp(5,G_getH(numBg)/2))
            numBg:addChild(minusSp)
            minusSp:setTouchPriority(-(self.layerNum-1)*20-6)
        end
    end
end
-- function acSjglSelItemType1SD:showItem()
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

function acSjglSelItemType1SD:tick()

end