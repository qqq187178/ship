-- 杂货铺 刷新消耗钻石的提示
acZhpRefreshCostSD=newSmallDialog:new()

function acZhpRefreshCostSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZhpRefreshCostSD:initContent()
    local appear = acZhpVoApi:getAppear()

    local descStr = self.dataTb.descStr
    local confirmFun = self.dataTb.confirmFun
    local costInfo = self.dataTb.costInfo

    local descBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-53), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.dialogWidth-20, 130), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-80), descStr, G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="left"})

    -- 刷新按钮
    local function btnHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if confirmFun then
            confirmFun()
            self:close()
        end
    end
    local refreshBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth/2, 45),getlocal("dailyTaskFlush"),"newUI_btn5.png","newUI_btn5.png",btnHandler,{anchorCcp=ccp(0.5, 0.5)})
    -- 消耗道具展示
    local ownNum = playerVoApi:getGems()
    local nodew = 0
    local costNode=CCNode:create()
    costNode:setAnchorPoint(ccp(0.5, 0.5))
    costNode:setPosition(ccp(self.dialogWidth/2, 95))
    self.bgLayer:addChild(costNode, 1)

    local coinIcon = G_getItemIcon(costInfo, 40, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    coinIcon:setAnchorPoint(ccp(nodew, 0.5))
    coinIcon:setPosition(0, 0)
    costNode:addChild(coinIcon, 1)
    nodew = nodew + 45
    
    local priceLb = G_addLb(costNode, ccp(nodew, 0), FormatNumber(costInfo.num), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    if ownNum < costInfo.num then
        priceLb:setColor(G_ColorRed)
        refreshBtn:setEnabled(false)
    end
    nodew = nodew + G_getW(priceLb) 
    costNode:setContentSize(CCSizeMake(nodew,1))
end

function acZhpRefreshCostSD:dispose()
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end