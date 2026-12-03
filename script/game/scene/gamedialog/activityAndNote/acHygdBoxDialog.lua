acHygdBoxDialog=commonDialog:new()

function acHygdBoxDialog:new(cb)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    nc.cb = cb

    G_ap("public/acYdlb/acYdlb")
    G_ap("public/joinAllianceFirst/joinAllianceFirst")

    return nc
end

function acHygdBoxDialog:initForbigLayer()
    local function touch()
        self:close()
    end
    self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
    self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.forbidLayer:setContentSize(G_VisibleSize)
    --self.forbidLayer:setOpacity(10)
    self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.forbidLayer);

    local function nilfun()
    end
    local iBkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hygd_bkg1.png",CCRect(100, 100, 10, 10),nilfun)
    iBkg:setTouchPriority(-(self.layerNum-1)*20-3)
    iBkg:setContentSize(CCSizeMake(610, 742))
    iBkg:setAnchorPoint(ccp(0.5,0.5))
    iBkg:setPosition(ccp(G_getW(self.bgLayer)/2,G_getH(self.bgLayer)/2))
    self.bgLayer:addChild(iBkg);
    self.iBkg = iBkg
end

function acHygdBoxDialog:initTableView()
    local vo=acHygdVoApi:getAcVo()

    self:initForbigLayer()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setVisible(false)

    G_addLb(self.iBkg, ccp(G_getW(self.iBkg)-30,G_getH(self.iBkg)-95), getlocal("activity_oldUserReturn_rewardTitle"), G_getLS(30,18), {anchorCcp=ccp(1,1),fColor=G_PropertyColor23})
    G_addWrapLb(self.iBkg, ccp(G_getW(self.iBkg)-30,G_getH(self.iBkg)-140), getlocal("ac_hygd_boxDialog_desc"), G_getLS(20,14), 280, {anchorCcp=ccp(1,1),fColor=G_subTitleColor,lbType="right"})

    local cfg = acHygdVoApi:getCfg()
    local group = vo.giftGroup
    local lbPosX = {35,225,415}
    for i = 1, 3, 1 do
        local rateLb = G_addLb(self.iBkg, ccp(lbPosX[i],G_getH(self.iBkg)-255), getlocal("ac_nyx_rebate"), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
        local rate
        if G_isZhCNorZhTW() == true then
            rate = tostring(cfg.giftList[group][i].rateCN*1000)
        else
            rate = tostring(cfg.giftList[group][i].rateGem*1000)
        end
        local num1 = G_addSp(rateLb, ccp(G_getW(rateLb),G_getH(rateLb)/2-2), "ac_ydlb_"..string.sub(rate,1,1)..".png", {anchorCcp=ccp(0,0.5),scale=0.3})
        local num2 = G_addSp(num1, ccp(G_getW(num1)-8,G_getH(num1)/2), "ac_ydlb_"..string.sub(rate,2,2)..".png", {anchorCcp=ccp(0,0.5)})
        local num3 = G_addSp(num2, ccp(G_getW(num2)-8,G_getH(num2)/2), "ac_ydlb_"..string.sub(rate,3,3)..".png", {anchorCcp=ccp(0,0.5)})
        local num4 = G_addSp(num3, ccp(G_getW(num3)-8,G_getH(num3)/2), "ac_ydlb_"..string.sub(rate,4,4)..".png", {anchorCcp=ccp(0,0.5)})
        G_addSp(num4, ccp(G_getW(num4)-8,G_getH(num4)/2), "ac_ydlb_per.png", {anchorCcp=ccp(0,0.5)})

        local function boxFun()
            local td = acHygdBoxSDialog:new(FormatItem(cfg.giftList[group][i].r,nil,true))
            local params = {layerNum = self.layerNum+2, titleStr = getlocal("ac_hygd_boxDialog_title"), width = 560, height = 680}
            td:init(params)
        end
        G_addSp(self.iBkg, ccp(lbPosX[i]-10,260), "ac_hygd_"..group.."_"..i..".png", {anchorCcp=ccp(0,0),layerNum=self.layerNum+1,callFun=boxFun})

        local vippointSp = G_addSp(self.iBkg, ccp(lbPosX[i]+30,300), "vipPoint.png", {anchorCcp=ccp(0,0.5),scale=0.4})
        if G_isZhCN() == false then
            G_addLb(self.iBkg, ccp(lbPosX[i]+70,300), "+"..cfg.giftList[group][i].vipPointGem, 20, {anchorCcp=ccp(0,0.5)})
        else
            G_addLb(self.iBkg, ccp(lbPosX[i]+70,300), "+"..cfg.giftList[group][i].vipPointCN, 20, {anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.iBkg, ccp(lbPosX[i]+80,260), getlocal("ac_hygd_boxDialog_boxtitle_"..group.."_"..i..""), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

        local temp = vo.giftBuy[i][1]
        local btnEnable = true
        if cfg.giftList[group][i].limit then
            G_addLb(self.iBkg, ccp(lbPosX[i]+80,225), getlocal("ac_allianceshare_lab11",{temp,cfg.giftList[group][i].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
            if vo.giftBuy[i][2] >= cfg.giftList[group][i].limit then
                btnEnable = false
            end
        end

        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum=RMBTb[cfg.giftList[group][i].chargeCN].rmb
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        if G_isZhCN() == false then
            moneyNum=G_getMoney_ac(cfg.giftList[group][i].chargeGem)
            if moneyNum == 0 then
                moneyNum = G_getMoney_new(cfg.giftList[group][i].chargeGem)
            end
        end
        local btnStr = moneyNum..mType --有限购次数 joinalliance_first_btn_ylight
        local function zgBuy()
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                -- local function realSwitchSubTab(fn,data)
                --     local ret,sData=base:checkServerData(data)
                --     if ret==true and sData.data.hygd then
                --         G_closeAllCommonDialog()
                --     end
                -- end
                -- socketHelper:hygd_zgtest(i, realSwitchSubTab)
				----- 直购测试接口 --------
            else
                local parStr=(zgmatchCfg.hygd+cfg.giftList[group][i].chargeCN-1).."_"..i
				if G_isZhCN() == false then
					parStr=(zgmatchCfg.hygd+cfg.giftList[group][i].chargeGem-1).."_"..i
					G_goZeroPay(cfg.giftList[group][i].chargeGem,parStr,self.layerNum+1)
					G_closeAllCommonDialog()
                    G_closeAllSmallDialog()
				else
					vipVoApi:gotoRecharge_forZeroPay(cfg.giftList[group][i].chargeCN, parStr)
					G_closeAllCommonDialog()
                    G_closeAllSmallDialog()
				end
            end
        end
        local function getReward()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.hygd then
                    acHygdVoApi:updateData(sData.data.hygd) 
                    FormatItem2(sData.data.hygd.rewards, true, true)
                    if self.cb then
                        self.cb()
                    end
                    self:close()
                end
            end
            socketHelper:hygd_getGiftReward(i,realSwitchSubTab)
        end
        local btnFun = zgBuy
        if vo.giftBuy[i][1] > vo.giftBuy[i][2] then
            btnFun = getReward
            btnStr = getlocal("daily_scene_get")
        end
        G_addBtn(self.iBkg, self.layerNum+1, ccp(lbPosX[i]+80,180), btnStr, "joinalliance_first_btn_ylight.png", "joinalliance_first_btn_ylight.png", btnFun, {enabled=btnEnable,anchorCcp=ccp(0.5,0.5)})
    end

end


function acHygdBoxDialog:tick()

end

function acHygdBoxDialog:update()

end


function acHygdBoxDialog:dispose()
    self = nil
    G_rp("public/acYdlb/acYdlb")
    G_rp("public/joinAllianceFirst/joinAllianceFirst")
end
