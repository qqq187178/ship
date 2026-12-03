acQdjmSupplySD=newSmallDialog:new()

function acQdjmSupplySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acQdjmSupplySD:initOtherParams(params)

end

function acQdjmSupplySD:initContent()
    self.blackAlphaOpacity = 210
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 640,671
    self.cfg = acQdjmVoApi:getAcCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acBzld/ac_bzld_bjzcx_bg.png", ccp(G_SW /2,G_SH*0.5), {anchorCcp=ccp(0.5,0.5)})
    local tlb = G_addWrapLb(bg,ccp(320,439),getlocal("ac_bzld_bjzcx"),G_getLS(36,30),400, {fColor = ccc3(253,251,231),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local tips1 = G_addWrapLb(bg,ccp(320,326),getlocal("ac_bzld_bj_tips"),G_getLS(20,20),400, {fColor1 = ccc3(255,183,15),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local node2 = G_addNode(bg,ccp(94,208),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})

    local rd2 = acQdjmVoApi:getSupplyRewardList()
    local posTbx2 = G_getIconSequencePosx(2,98,G_getCx(node2),#rd2)
    for k, v in pairs(rd2) do
        local item = G_addItem(node2,self.layerNum +1,ccp(posTbx2[k],G_getH(node2) / 2),80,v,{isShowNum = true,callFun = nil,anchorCcp = ccp(0.5,0.5)})
    end

    local function buyFun()
        local state = acQdjmVoApi:isupply()
        if not state then
            local function socketCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret == true then
                    if sData.data then
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            acQdjmVoApi:updateData(sData.data.qdjm)
                            if sData.data.qdjm.reward then
                                FormatItem2(sData.data.qdjm.reward, true, true)
                            end
                            if self.dataTb.callback then
                                self.dataTb.callback()
                            end
                            self:close()
                        end
                    end
                end
            end
            socketHelper:qdjm_claim(socketCallback)
        end
    end
    local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, 102),"","ac_bzld_btn_cz.png","ac_bzld_btn_cz.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,0.5), touchNum=5})
    self.giftBtn = btn
    self.giftLb = lb
    self.giftLb:setColor(ccc3(74,41,0))
    self.giftLb:setPositionY(lb:getPositionY() + 4)
    self:refreshGiftBtn()
end

function acQdjmSupplySD:refreshGiftBtn()
    local state = acQdjmVoApi:isupply()
    local leftBuyStr
    if state then
        leftBuyStr = getlocal("activity_hadReward")
    else
        leftBuyStr = getlocal("daily_scene_get")
    end
    self.giftLb:setString(leftBuyStr)
    self.giftBtn:setEnabled(not state)
end

function acQdjmSupplySD:dispose()
    G_rj("public/acBzld/ac_bzld_bjzcx_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




