shipFMGiftSD=newSmallDialog:new()

function shipFMGiftSD:new()
    local nc={}
    setmetatable(nc, self)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.__index=self
    self.curIndex = 1
    self.bkg = "BlackBg.png"
    self.bkgRect = CCRect(2,2,2,2)
    self.switchArr= {}
    return nc
end 

function shipFMGiftSD:initContent()
    self.bgLayer:setOpacity(120)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self:initTableView()
end

function shipFMGiftSD:initTableView()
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

     --限购文本描述
    self.limitLb = G_addWrapLb(getRewardBtn, ccp(G_getW(getRewardBtn) / 2,G_getH(getRewardBtn) + 5), "", G_getLS(18,16), 400, {anchorCcp=ccp(0.5, 0), lbType="center"})

    --vip点
    local vipPic = G_addSp(getRewardBtn, ccp(getRewardBtn:getContentSize().width + 20, G_getH(getRewardBtn) / 2), "vipPoint.png",{anchorCcp=ccp(0.5, 0.5), scale=0.5})
    self.vipScore = G_addLb(vipPic, ccp(G_getW(vipPic) + 5 , G_getH(vipPic) / 2 ),"",22,{scale = 2,anchorCcp = ccp(0, 0.5),fColor = ccc3(255, 227, 122)})

    local lb = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - 781),getlocal("sc_mining_gift_tips1"),G_getLS(18,16),G_SW, {fColor = ccc3(249, 169, 98),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_getPy(aa) - 69),getlocal("ac_kxdllj_lb1"),G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    self.giftData = shipFormationVoApi:getGiftData()

    self:initSwitchTab()
    self:setSwitchTab(self.curIndex)
    self:updateUI()
end

function shipFMGiftSD:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.curData = self.giftData[self.curIndex]
    if G_isGermony() == true then
        self.vipScore:setString("+" ..self.curData.vipPointGEM)
    elseif kingBattleVoApi:getPlatId() == "ship_us" then
        self.vipScore:setString("+" ..self.curData.vipPointNA)
    else
        self.vipScore:setString("+" ..self.curData.vipPointCN)
    end
    local str = self.curData.resetDays == 1 and "sc_mining_gift_tips2" or "sc_mining_gift_tips3"
    self.limitLb:setString(getlocal(str,{self.curData.ynum,self.curData.limit}))
    
    self.getRewardBtn:setEnabled(true)
    if self.curData.state == 1 then
        self.getRewardlabel:setString(getlocal("daily_scene_get"))
    elseif self.curData.state == 2 then
        self.getRewardlabel:setString(getlocal("ac_yjqx_box_shop_tips"))
        self.getRewardBtn:setEnabled(false)
    else
        local str = shipFormationVoApi:getGiftRMB(self.curData)
        self.getRewardlabel:setString(str)
    end 
    local bstr = self.curData.state == 1 and "sf_wk_gift_btn2.png" or "sf_wk_gift_btn.png"
    G_changeBtnNormalImage(self.getRewardBtn,bstr)
    self:refreshRewardList()
end

function shipFMGiftSD:refreshRewardList()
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

function shipFMGiftSD:initSwitchTab()
    local function switchFunc(t1,t2,tag)
        if self.curIndex == tag then
            return
        end
        self:setSwitchTab(tag)
        self.curIndex = tag
        self:updateUI()
    end
    local xpos = {31,323}
    for i = 1, 2 do
        local sp = G_addSp(self.bgLayer, ccp(xpos[i],G_SH - 577),"mining_gift_tab1.png", {tag = i,callFun = switchFunc,layerNum = self.layerNum, anchorCcp=ccp(0,1), childNum=1})
        local lb = G_addWrapLb(sp, getCenterPoint(sp),getlocal("sc_mining_gift_tab"..i),G_getLS(30,26),290, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        self.switchArr[i] = {sp = sp}
    end
end


function shipFMGiftSD:setSwitchTab(tag)
    for key, value in pairs(self.switchArr) do
        local str = tag == key and "mining_gift_tab2.png" or "mining_gift_tab1.png"
        G_changeSprite(value.sp, str)
    end
end

--1可领取 0已领取 2已售馨
function shipFMGiftSD:clickBtnBack()
    local state = self.curData.state
    if state == 1 then        --免费或者领取
        local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                shipFormationVoApi:initData(sData.data)
                if sData.data.crazytank then    --挖矿道具 移植 很乱 没办法
                    local vo = crazytankMineVoApi:getVo()
                    vo:updateSpecialData(sData.data.crazytank)
                end
                if self.dataTb.callback then
                    self.dataTb.callback(true)
                end
                if sData.data.reward then
                    FormatItem2(sData.data.reward,nil,true)
                end
                self.giftData = shipFormationVoApi:getGiftData()
                self:updateUI()
            end
        end
        socketHelper:shipFormation_receivegift(self.curData.gfId,ttcallFun)
    elseif state == 0 then
        if G_curPlatName()=="0" then 
            -- ------- 直购测试接口 --------
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData then
                    if self.dataTb.callback then
                        self.dataTb.callback()
                    end
                    self:close()
                end
            end
            local parStr=(zgmatchCfg.shipFormation  + self.curData.rechargeCN - 1).."_".. self.curData.gfId
            socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
            ----- 直购测试接口 --------
        else
            local parStr=(zgmatchCfg.shipFormation  + self.curData.rechargeCN - 1).."_".. self.curData.gfId
            if kingBattleVoApi:getPlatId() == "ship_us" then
                parStr=(zgmatchCfg.shipFormation  + self.curData.rechargeNA - 1).."_".. self.curData.gfId
                G_goZeroPay(self.curData.rechargeNA, parStr,self.layerNum)
            else
                if G_isZhCN() == false then
                    parStr=(zgmatchCfg.shipFormation + self.curData.rechargeGEM - 1).."_"..self.curData.gfId
                    G_goZeroPay(self.curData.rechargeGEM, parStr, self.layerNum) 
                else
                    vipVoApi:gotoRecharge_forZeroPay(self.curData.rechargeCN, parStr)
                end
            end
            if self.dataTb.callback then
                self.dataTb.callback()
            end
            self:close()
        end
    end
end

function shipFMGiftSD:dispose()
    G_rj("public/shipFormation/acMining_gift_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
