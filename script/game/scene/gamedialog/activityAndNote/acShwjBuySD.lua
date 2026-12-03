acShwjBuySD=newSmallDialog:new()

function acShwjBuySD:new()
    local nc={}
    setmetatable(nc, self)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.__index=self
    self.curIndex = 1
    self.bkg = "BlackBg.png"
    self.bkgRect = CCRect(2,2,2,2)
    self.switchArr= {}

    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    G_ap("public/shipFormation/acMiningEff1")
    G_ap("public/shipFormation/acMining")
    G_ap("public/acShwj/acShwj")
    return nc
end 

function acShwjBuySD:initContent()
    self.bgLayer:setOpacity(120)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self:initTableView()
end

function acShwjBuySD:initTableView()
    local midBg = G_addSp_noPlist(self.bgLayer, "public/shipFormation/acMining_gift_bg.png", ccp(G_SW/ 2,G_SH - 79), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addOneEff(midBg, ccp(195,512), 10, "mining_gift_light_", {delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.rewardLayer:setPosition(0,0)
    self.bgLayer:addChild(self.rewardLayer,2)
    
    local getFucn = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:clickBtnBack()
    end
    --领取奖励
    local getRewardBtn,aa,getRewardlabel = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2,G_SH- 865), getlocal("activity_continueRecharge_reward"), "sf_wk_gift_btn.png", "sf_wk_gift_btn.png", getFucn, {anchorCcp=ccp(0.5, 0.5), tag=2, childNum=5})
    self.getRewardBtn = getRewardBtn
    self.getRewardlabel = getRewardlabel
    self.getRewardBtn:setSelectedImage(nil)
    getRewardlabel:setColor(ccc3(74,38, 0))
    getRewardlabel:setPositionY(getRewardlabel:getPositionY() + 3)
    self.btnGoldSp=G_addSp(getRewardBtn, ccp(1,1), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})
    self.btnGoldSp:setVisible(false)

     --限购文本描述
    self.limitLb = G_addWrapLb(getRewardBtn, ccp(G_getW(getRewardBtn) / 2,G_getH(getRewardBtn) + 10), "", G_getLS(18,16), 400, {anchorCcp=ccp(0.5, 0), lbType="center"})

    --vip点
    self.vipPic = G_addSp(getRewardBtn, ccp(getRewardBtn:getContentSize().width + 20, G_getH(getRewardBtn) / 2), "vipPoint.png",{anchorCcp=ccp(0.5, 0.5), scale=0.5})
    self.vipScore = G_addLb(self.vipPic, ccp(G_getW(self.vipPic) + 5 , G_getH(self.vipPic) / 2 ),"",22,{scale = 2,anchorCcp = ccp(0, 0.5),fColor = ccc3(255, 227, 122)})

    -- local lb = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - 781),getlocal("sc_mining_gift_tips1"),G_getLS(18,16),G_SW, {fColor = ccc3(249, 169, 98),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_getPy(aa) - 55),getlocal("ac_kxdllj_lb1"),G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    self.giftData = acShwjVoApi:getGiftData()

    self:initSwitchTab()
    self:setSwitchTab(self.curIndex)
    self:updateUI()
end

function acShwjBuySD:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.curData = self.giftData[self.curIndex]
    if self.curData.bt==2 then
        self.vipScore:setString("")
        self.vipPic:setVisible(false)
    else
        self.vipPic:setVisible(true)
        if G_isGermony() == true then
            self.vipScore:setString("+" ..self.curData.vGEM)
        else
            self.vipScore:setString("+" ..self.curData.vCN)
        end
    end
    if self.curData.nums<99999 then
        if self.curData.ir==1 then
            self.limitLb:setString(getlocal("ac_shwj_buy_tips1",{self.curData.nums-self.curData.ynum}))
        else
            self.limitLb:setString(getlocal("ac_shwj_buy_tips2",{self.curData.nums-self.curData.ynum}))
        end
    else
        self.limitLb:setString("")
    end
    self.getRewardBtn:setEnabled(true)
    self.btnGoldSp:setVisible(false)
    if self.curData.state == 1 then
        self.getRewardlabel:setString(getlocal("daily_scene_get"))
    elseif self.curData.state == 2 then
        self.getRewardlabel:setString(getlocal("ac_yjqx_box_shop_tips"))
        self.getRewardBtn:setEnabled(false)
    else
        if self.curData.bt==1 then
            local str = acShwjVoApi:getGiftRMB(self.curData)
            self.getRewardlabel:setString(str)
        else
            self.getRewardlabel:setString("  "..self.curData.p)
            self.btnGoldSp:setVisible(true)
            self.btnGoldSp:setPosition(65, G_getPy(self.getRewardlabel))
        end
    end 
    local bstr = self.curData.state == 1 and "sf_wk_gift_btn2.png" or "sf_wk_gift_btn.png"
    G_changeBtnNormalImage(self.getRewardBtn,bstr)
    self:refreshRewardList()
end

function acShwjBuySD:refreshRewardList()
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
    end
    
    local itemW1 = 100
    local midW1 = 30
    local tb = FormatItem(self.curData.r, nil, true)
    local num  = SizeOfTable(tb)
    local width = num * itemW1 + ((num - 1) * midW1)
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,G_SW / 2,num)
    for k,v in pairs(tb) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(posXTb[k],G_SH - 713))
        self.rewardLayer:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end
end

function acShwjBuySD:initSwitchTab()
    local cfg = acShwjVoApi:getAcCfg()
    local function switchFunc(t1,t2,tag)
        if self.curIndex == tag then
            return
        end
        self:setSwitchTab(tag)
        self.curIndex = tag
        self:updateUI()
    end
    local idx = 0
    for k,v in pairs(cfg.giftList) do
        local sx = G_getCenterSx(G_SW,30,idx,60) - 150 + idx*90
        idx = idx + 1
        local sp = G_addSp(self.bgLayer, ccp(sx,G_SH - (G_SH<1136 and 950 or 1000)),"ac_shwj_select1.png", {tag = idx,callFun = switchFunc,layerNum = self.layerNum, anchorCcp=ccp(0.5,0.5), childNum=1})
        self.switchArr[idx] = {sp = sp}
    end
    local len = idx

    local function leftPageFun()
        self.curIndex = self.curIndex-1
        if self.curIndex<1 then
            self.curIndex = len
        end
        self:setSwitchTab(self.curIndex)
        self:updateUI()
    end
    local function rightPageFun()
        self.curIndex = self.curIndex+1
        if self.curIndex>len then
            self.curIndex = 1
        end
        self:setSwitchTab(self.curIndex)
        self:updateUI()
    end
    G_addSp(self.bgLayer, ccp(30,G_SH - 715),"ac_shwj_arrow.png", {callFun = leftPageFun,layerNum = self.layerNum, anchorCcp=ccp(0.5,0.5), childNum=1})
    local rightSp = G_addSp(self.bgLayer, ccp(G_SW-30,G_SH - 715),"ac_shwj_arrow.png", {callFun = rightPageFun,layerNum = self.layerNum, anchorCcp=ccp(0.5,0.5), childNum=1})
    rightSp:setFlipX(true)
end


function acShwjBuySD:setSwitchTab(tag)
    for key, value in pairs(self.switchArr) do
        local str = tag == key and "ac_shwj_select1.png" or "ac_shwj_select2.png"
        G_changeSprite(value.sp, str)
    end
end

--1可领取 0已领取 2已售馨
function acShwjBuySD:clickBtnBack()
    local state = self.curData.state

    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then

            playerVoApi:setGems(playerVoApi:getGems()-(self.curData and self.curData.p or 0))
            if sData.data.shwj then
                acShwjVoApi:updateData(sData.data.shwj)
            end
            if self.dataTb.callback then
                self.dataTb.callback(true)
            end
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true,nil,self.bgLayer)
            end
            G_dadian2("ac_shwj_buy_"..self.curData.gfId, 1)
            self.giftData = acShwjVoApi:getGiftData()
            self:updateUI()
        end
    end
    if self.curData.bt==2 then
        socketHelper:shwj_buy(self.curData.gfId,ttcallFun)
    elseif state == 1 then
        socketHelper:shwj_zgreward(self.curData.gfId,ttcallFun)
    elseif state == 0 then
        local parStr=(zgmatchCfg.shwj  + self.curData.rCN - 1).."_".. self.curData.gfId
        if G_isZhCN() == false then
            parStr=(zgmatchCfg.shwj + self.curData.rGEM - 1).."_"..self.curData.gfId
            G_goZeroPay(self.curData.rGEM, parStr, self.layerNum)
        else
            vipVoApi:gotoRecharge_forZeroPay(self.curData.rCN, parStr)
        end
        if self.dataTb.callback then
            self.dataTb.callback()
        end
        self:close()
    end
end

function acShwjBuySD:dispose()
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    G_rp("public/shipFormation/acMiningEff1")
    G_rp("public/shipFormation/acMining")
    G_rp("public/acShwj/acShwj")
    G_rj("public/shipFormation/acMining_gift_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
