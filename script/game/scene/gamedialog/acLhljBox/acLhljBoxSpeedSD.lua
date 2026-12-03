acLhljBoxSpeedSD=newSmallDialog:new()

function acLhljBoxSpeedSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acLhljBoxSpeedSD:initOtherParams(params)

end

function acLhljBoxSpeedSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local mw,mh = 482,393
    self.vo = acLhljBoxVoApi:getVo()
    self.cfg = acLhljBoxVoApi:getCfg()

    self.needSpeedupTime = self.vo.boxup_et - base.serverTime

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_auto_speed.png", ccp(G_SW /2,G_SH - 366), {anchorCcp=ccp(0.5,1)})
    self.bg = bg
    
    local tlb = G_addWrapLb(bg,ccp(mw / 2,mh - 23),getlocal("accelerateBuild"),G_getLS(26, 22),G_getW(bg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end
    G_addSp(bg,ccp(mw - 10,mh - 8),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local icon = G_addSp(bg,ccp(mw / 2,mh - 65),"ac_lhlj_item_p3.png",{anchorCcp = ccp(0.5,1)})

    local numBg = G_addScale9Sp(bg, ccp(mw / 2,mh - 174), "ac_lhlj_num_bg_sc9.png", CCRect(12,12, 1, 1), CCSizeMake(204,36), { anchorCcp = ccp(0.5,1)})

    local needNum = math.ceil(self.needSpeedupTime / self.cfg.timeup[2])

    self.ownNum = acLhljBoxVoApi:getResourceNum("p3")
    self.maxNum = math.min(needNum, self.ownNum)
    self.num = self.maxNum

    self.numLb = G_addLb(numBg, getCenterPoint(numBg), self.maxNum, 22, {fColor = ccc3(37,57,64),anchorCcp = Anchor.MiddleCenter, zorder = 3})

    self.speedupTimeLb = G_addLb(bg, ccp(mw * 0.5, 129), getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(0)}), 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3, fColor = ccc3(66,169,118)})
    
    local function refresh()
        self.numLb:setString(string.format("%d/%d", self.num, self.maxNum))
        self.speedupTimeLb:setString(getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(self.num * self.cfg.timeup[2])}))
    end

    local upFunc = function()
        if self.num == 0 then
            G_showTipsDialog(getlocal("crazytank_speeduptip1"))
            do return end
        end

        local p6num = acLhljBoxVoApi:getResourceNum("p3")
        if p6num < self.num then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("ac_lhlj_p3_name")}))
            do return end
        end

        acLhljBoxVoApi:sockRequest("box.upgradespeedup", {num = self.num}, function (...)

            G_showTipsDialog(getlocal("crazytank_speedupsuccess"))
            eventDispatcher:dispatchEvent("LhljBox.message",{type = "box.speed"})
            self:close()
           
        end)
    end
    local up_btn = G_addSp(bg,ccp(mw / 2,41),"ac_lhlj_btn_green.png",{callFun = upFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local up_title = G_addWrapLb(up_btn,getCenterPoint(up_btn),getlocal("confirm"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.up_title = up_title
    self.up_btn = up_btn

    local addUpFunc = function()
        self.num = math.max(self.num - 1, 0)
        refresh()
    end
    -- -1
    local sub = G_addSp(numBg,ccp(-10,18),"ac_lhlj_prop_sub.png",{scale = 1.1,callFun = addUpFunc,layerNum =self.layerNum,anchorCcp = ccp(1,0.5)})

    local addjsFunc = function()
        self.num = math.min(self.maxNum, self.num + 1)
        refresh()
    end
     -- +1
    local add = G_addSp(numBg,ccp(G_getW(numBg) + 10,18),"ac_lhlj_prop_add.png",{scale = 1.1,callFun = addjsFunc,layerNum =self.layerNum,anchorCcp = ccp(0,0.5)})

    refresh()
end

function acLhljBoxSpeedSD:upBoxFunc()
    local state = acLhljBoxVoApi:getBoxUpState()
    if state == 1 then
        self.vo = acLhljBoxVoApi:getVo()

        if self.vo.boxlv >= self.cfg.maxboxlv then
            do return end
        end

        if self.vo.boxup >= self.nextboxlvcfg.lvup then
            G_showTipsDialog(getlocal("crazytank_upgradefull"))
            do return end
        end

        local cost = self.nextboxlvcfg.p2
        if self.vo.p2 < cost then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("commonPropName_crazytank_p2")}))
            do return end
        end

        acLhljBoxVoApi:sockRequest("box.buyupgrade", {}, function (...)
            self:refreshView()
        end)
    elseif  state == 2 then
        acLhljBoxVoApi:sockRequest("box.upgrade", {}, function (...)
            self:refreshView()
        end)
    elseif state == 3 then      --加速

    end
   
end

function acLhljBoxSpeedSD:tick()
   
end


function acLhljBoxSpeedSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




