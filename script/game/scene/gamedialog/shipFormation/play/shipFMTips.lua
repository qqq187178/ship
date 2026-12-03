shipFMTips=newSmallDialog:new()

function shipFMTips:new()
    local nc={}
    setmetatable(nc, self)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.__index=self
    self.bkg = "BlackBg.png"
    self.bkgRect = CCRect(2,2,2,2)
    self.switchArr= {}
    return nc
end 

function shipFMTips:initContent()
    self.bgLayer:setOpacity(0)
    self.blackTouchCloseBg:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self:initTableView()
end

function shipFMTips:initTableView()
    local cbg = G_addScale9Sp(self.bgLayer, ccp(G_SW / 2,G_SH / 2), "TankInforPanel.png", CCRect(130, 50, 1, 1), CCSizeMake(449, 139), {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(cbg,getCenterPoint(cbg),self.dataTb.tipsStr,G_getLS(22,18),449, {anchorCcp=ccp(0.5,0.5), lbType="center",})
end 

function shipFMTips:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
