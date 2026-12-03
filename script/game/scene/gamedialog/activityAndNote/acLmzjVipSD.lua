acLmzjVipSD=newSmallDialog:new()

function acLmzjVipSD:new(callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = callBack

    -- G_ap("public/acBsky/acBsky")

	return nc
end

function acLmzjVipSD:initContent()
    self.closeBtn:setVisible(false)
    self.bgLayer:setOpacity(0)

    G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,0), opacity=220,layerNum=self.layerNum,touchNum=3,callFun=function()
            self:close()
        end})

    local vo = acLmzjVoApi:getAcVo()
    local acCfg = acLmzjVoApi:getCfg()

    local bkgSp = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "aclmzj_vipBkg.png", {anchorCcp = ccp(0.5,0.5)})
    local sx = 480
    local sy = G_getH(bkgSp)-280
    local titleLb = G_addLb(bkgSp, ccp(sx+136, sy), getlocal("acLmzj_task_vip_title"), G_getLS(52, 25),{ anchorCcp = ccp(1, 0.5), fColor=ccc3(35,24,13)})
    local titleLb2 = G_addLb(bkgSp, ccp(G_getPx(titleLb)-2, G_getPy(titleLb)-2), getlocal("acLmzj_task_vip_title"), G_getLS(52, 25),{ anchorCcp = ccp(1, 0.5), childNum=2, fColor=ccc3(255,254,216)})
    local descLb = G_addLb(bkgSp, ccp(G_SW-20, sy-58), getlocal("acLmzj_task_vip_desc", {acCfg.coinshow}), G_getLS(22,18),{ anchorCcp = ccp(1, 0.5), fColor=ccc3(255,227,122)})
    G_addLb(bkgSp, ccp(G_SW*0.5, sy-106), getlocal("acLmzj_task_vip_title_s1"), G_getLS(22,18),{ anchorCcp = ccp(0.5, 0.5)})
    G_addLb(bkgSp, ccp(G_SW*0.5, sy-415), getlocal("acLmzj_task_vip_title_s2"), G_getLS(22,18),{ anchorCcp = ccp(0.5, 0.5), fColor=ccc3(255,255,228)})

    -- reward1
    local iw = 100
    local rdTb = FormatItem(acCfg.show, true, true)
    local qx = G_getCenterSx(G_getW(bkgSp),iw,#rdTb,20)
    for k,v in pairs(rdTb) do
  		local sx = 20+qx + (iw+10) * (k-1)
  		local sy = sy - 236
    	G_addItem(bkgSp, self.layerNum, ccp(sx, sy), iw, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
    end

    -- reward1
    local rdTb = FormatItem(acCfg.payreward, true, true)
    local qx = G_getCenterSx(G_getW(bkgSp),iw,#rdTb,20)
    for k,v in pairs(rdTb) do
  		local sx = qx + (iw+10) * (k-1)
  		local sy = sy - 500
    	G_addItem(bkgSp, self.layerNum, ccp(sx, sy), iw, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
    end

    -- btn
    local payIdx = acCfg.pay[1]
    local vipNum = acCfg.vippoint[1]
    if G_isGermony() then
        payIdx = acCfg.pay[2]
        vipNum = acCfg.vippoint[2]
    elseif G_checkPlatIsUs()==true then
        payIdx = acCfg.pay[3]
        vipNum = acCfg.vippoint[3]
    end
    local function buyFun()
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                self:close()
                G_closeAllCommonDialog()
            end
            local parStr=zgmatchCfg.lmzj+payIdx-1
            socketHelper:acPay_test("lmzj", parStr, callBack)
            ----- 直购测试接口 --------
        else
            self:close()
            G_closeAllCommonDialog()
            local parStr=(zgmatchCfg.lmzj+payIdx-1)
            G_gotoPay(payIdx,parStr,self.layerNum)
        end
    end

    local function drawFun()
        if self.callBack then
            self:close()
            self.callBack()
        end
    end

    if vo.zgFlag==nil or vo.zgFlag~=1 then
        local leftBuyStr=G_getMoneyName2(payIdx)
        local btn,xx,lb = G_addBtn(bkgSp,self.layerNum,ccp(G_SW*0.5, 66),leftBuyStr,"acLmzj_vipBtn.png","acLmzj_vipBtn.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=5})
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
        -- G_addWrapLb(bannerSp, ccp(G_SW-150, 80), getlocal("ac_techPlane_payBtn_desc"), G_getLS(20,18), 260, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        local addVipLb=G_addLb(bkgSp, ccp(G_SW*0.5, 26), vipNum, 20, {anchorCcp=ccp(0,0.5)})
        local vipSp=G_addSp(bkgSp, ccp(G_getPx(addVipLb)-5, 26), "vipPoint.png" , {anchorCcp=ccp(1, 0.5), scale=0.4})
    elseif vo.isPayDraw==false then
        local btn,xx,lb = G_addBtn(bkgSp,self.layerNum,ccp(G_SW*0.5, 66),getlocal("daily_scene_get"),"acLmzj_vipBtn.png","acLmzj_vipBtn.png",drawFun,{anchorCcp=ccp(0.5,0.5), touchNum=5})
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
    else
        local btn,xx,lb = G_addBtn(bkgSp,self.layerNum,ccp(G_SW*0.5, 66),getlocal("activity_hadReward"),"acLmzj_vipBtn.png","acLmzj_vipBtn.png",function()end,{anchorCcp=ccp(0.5,0.5), touchNum=5})
        btn:setEnabled(false)
        lb:setFontSize(22)
        lb:setColor(ccc3(64,45,30))
    end
end