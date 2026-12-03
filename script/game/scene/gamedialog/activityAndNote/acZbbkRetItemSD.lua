-- 装扮宝库 返还道具的提示
acZbbkRetItemSD=newSmallDialog:new()

function acZbbkRetItemSD:new(itemNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.itemNum = itemNum or 0

    G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

function acZbbkRetItemSD:initContent()
    self.closeCallFunc = self.dataTb.confirmFun
    
    -- 描述
    local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-120), getlocal("ac_zbbk_lbFund"), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1})
    -- 返还道具
    local iconSize = 40
    local nodeW = 0
    local nodeX = self.dialogWidth/2
    local nodeY = 95
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(itemNode, 3)

    local lbRet = G_addLb(itemNode, ccp(nodeW, 0), getlocal("activity_fzjk_arrow"), G_getLS(20,18), {anchorCcp=ccp(0, 0.5),childNum=1})
    nodeW = nodeW + G_getW(lbRet)

    -- 代币图标
    local itemInfo = acZbbkVoApi:getDrawPropInfo()
    local drawItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    drawItemIcon:setAnchorPoint(ccp(0, 0.5))
    drawItemIcon:setPosition(ccp(nodeW, 0))
    itemNode:addChild(drawItemIcon, 1)
    nodeW = nodeW + iconSize

    -- 代币返还数量
    local retNumLb = G_addLb(itemNode, ccp(nodeW, 0), "x"..self.itemNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    nodeW = nodeW + G_getW(retNumLb)

    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(nodeX, nodeY))
end

function acZbbkRetItemSD:dispose()
    if self.closeCallFunc then
        self.closeCallFunc()
    end
    G_rp("boatImage/newUI2/newUI_tankFactory")
    
    self.layerNum = nil
    self.selectNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end