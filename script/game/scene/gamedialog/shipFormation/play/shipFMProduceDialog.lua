shipFMProduceDialog=commonDialog:new()
function shipFMProduceDialog:new() 
    local nc={
        layerTab1=nil, 
        layerTab2=nil, 

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
        selectedTabIndex = 1
    }
    setmetatable(nc,self)
    nc.productArr = {}
    nc.needRefresh = false
    self.__index=self
    G_ap("public/shipFormation/sfProduceEff")
    return nc
end

function shipFMProduceDialog:dispose()
    self.layerNum = nil
    G_rp("public/shipFormation/sfProduceEff")
    G_rj("public/shipFormation/sf_produce_bg.png")
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function shipFMProduceDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        tabBtnItem:setScale(sc)
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20,tabY)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width,tabY)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 1
end


function shipFMProduceDialog:initTableView()

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.midBg = G_addSp_noPlist(self.bgLayer, "public/shipFormation/sf_produce_bg.png", ccp(G_SW/ 2,G_SH), {anchorCcp=ccp(0.5,1), childNum=0})

    --准备会议
    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:clickBtnBack()
    end
    local btnY = G_isIPad(75,222)
    local zbBtn,a,zbLb= G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW / 2,btnY),getlocal("sf_produce_zb"),"sf_produce_zb.png","sf_produce_zb.png",clickBtn,{fsize = G_getLS(26,22),anchorCcp = ccp(0.5,0.5)})
    zbLb:setColor(ccc3(66, 26, 0))
    zbLb:setPositionY(zbLb:getPositionY() + 17)
    --倒计时
    local lb_time = G_addWrapLb(zbBtn,ccp(G_getW(zbBtn) / 2,G_getH(zbBtn) + 10),"",G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0), lbType="center", childNum=1})

    --生产的道具
    local pro_dz = G_addSp(self.bgLayer,ccp(G_SW /2,G_SH - 752),"sf_produce_dz.png",{anchorCcp = ccp(0.5,0.5)})
    local lb_tips = G_addWrapLb(pro_dz,ccp(G_getW(pro_dz) / 2,40),"",G_getLS(18,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    local proNode = G_addNode(pro_dz,ccp(G_getW(pro_dz) / 2,123),{size = CCSizeMake(100, 100)})

    self.zbLb = zbLb
    self.zbBtn = zbBtn
    self.pro_dz = pro_dz
    self.proNode = proNode
    self.lb_tips = lb_tips
    self.lb_time = lb_time

    --会议持续特效 橙色 和 蓝色
    self.eff_hycx_cs = G_addOneEff(self.midBg, ccp(320,569), 10, "sf_produce_eff_cs_cx_", {delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.eff_hycx_ls = G_addOneEff(self.midBg, ccp(320,569), 10, "sf_produce_eff_ls_cx_", {delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    --会议完成特效 橙色 和 蓝色
    -- self.eff_hywc_cs = G_addOneEff(self.midBg, ccp(320,570), 10, "sf_produce_eff_cs_wc_", {isOne = true,scale = 2,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- self.eff_hywc_ls = G_addOneEff(self.midBg, ccp(320,570), 10, "sf_produce_eff_ls_wc_", {isOne = true,scale = 2,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    self.sc_tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - 200),"",G_getLS(18,16),G_SW, {fColor = ccc3(249, 169, 98),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.exp_tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH / 2 + 110),getlocal("ship_fm_exp_tips"),G_getLS(22,20),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    --fColor = G_tabTitleColorSelected,
    self.eff_hycx_cs:setVisible(false)
    self.eff_hycx_ls:setVisible(false)

    self:initTopProNode()

    self.panelLineBg:setOpacity(0)
    self:tabClick(0)
end

function shipFMProduceDialog:initTopProNode()
    if self.topNodeLayer and  G_isNull(self.topNodeLayer) == false then
        self.topNodeLayer:removeFromParentAndCleanup(true)
        self.topNodeLayer = nil
    end
    self.topNodeLayer = CCLayer:create()
    self.topNodeLayer:setAnchorPoint(ccp(0,0))
    self.topNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topNodeLayer,1)

    local clickPro = function(t1,t2,tag)
        local state,cfg,data = shipFormationVoApi:getProductState(self.selectedTabIndex)
        local skey = tag == 1 and "acPoint" or "exp"
        local pdata = data and data[3] 
        local num = pdata and pdata[skey] or 0
        local rnum = num > self.cfg[skey] and self.cfg[skey] or num
        local str = getlocal("player_photo_schedule",{FormatNumber(rnum),FormatNumber(self.cfg[skey])})
        shipFormationVoApi:showPopTips(self.layerNum + 1,str)
    end

    local pos = {179,465}
    local img = {"ls","cs"}  --sf_produce_eff_ls_cx_1
    for i=1,2 do
        local effImg = "sf_produce_eff_" .. img[self.selectedTabIndex] .. "_exp_"
        local node = G_addNode(self.topNodeLayer,ccp(pos[i],G_SH - 300),{size = CCSizeMake(228, 263)})
        local sp_f = G_addSp(node,getCenterPoint(node),"sf_produce_hyd_f.png",{anchorCcp = ccp(0.5,0.5)})
        local pImg = self.selectedTabIndex == 1 and "sf_produce_hyd_pro3.png" or "sf_produce_hyd_pro2.png"
        local proSpr,proSpr2 = AddProgramTimer(node,ccp(G_getW(node) / 2,G_getH(node) - 171),101,102,nil,"sf_produce_hyd_pro1.png",pImg,103,nil,nil,nil,nil,1)
        local sp_pro = tolua.cast(node:getChildByTag(101),"CCProgressTimer")
        local proBg = tolua.cast(node:getChildByTag(103),"CCProgressTimer")

        local lb_pro = G_addWrapLb(node,ccp(G_getW(node) / 2,G_getH(node) - 171),"",G_getLS(22,18),70, {anchorCcp=ccp(0.5,0.5), lbType="center",})
        local sp_mask = G_addSp(node,ccp(G_getW(node) / 2,G_getH(node) - 171),"sf_produce_hyd_mask.png",{callFun = clickPro,tag = i,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
        local eff_max = G_addOneEff(node, ccp(G_getW(node) / 2,94), 10, effImg, {delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        eff_max:setVisible(false)
        proSpr:setRotation(-90)
        proBg:setRotation(-90)
        self.productArr[i] = {eff_max = eff_max,sp_mask = sp_mask, lb_pro = lb_pro, node = node, sp_f = sp_f, proSpr = proSpr, proSpr2 = proSpr2, sp_pro = sp_pro, proBg = proBg}
    end
end

function shipFMProduceDialog:tabClick(idx,isEffect)
    if (idx + 1) == 2 then
        local able = shipFormationVoApi:checkOpenBzTab()
        if not able then
            G_showTipsDialog(getlocal("sf_produce_tab2_tips"))
            -- self.allTabs[2]:setEnabled(true)
            self:tabClickColor(0)
            self.selectedTabIndex= 1
            return 
        end
    end
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                self.selectedTabIndex=idx + 1
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
            else
                v:setEnabled(true)
            end
        end
    end

    callBack()
end

function shipFMProduceDialog:getDataByIdx(tabType)
    if tabType==nil then
        tabType=1
    end
    self:initTopProNode()
    self:updateView()
end

-- 1开启准备 2暂停准备 3开启会议 4结束会议(领取部署令) 5会议中 6部署完成
function shipFMProduceDialog:updateView()
    local state,cfg,data = shipFormationVoApi:getProductState(self.selectedTabIndex)
    self.cfg = cfg
    self.state = state
    self.productData = data or {}

    if self.proNode then
        self.proNode:removeAllChildrenWithCleanup(true)
    end

    local rd = FormatItem(self.cfg.getProp,nil,true)[1]
    local item = G_addItem(self.proNode,self.layerNum,getCenterPoint(self.proNode),100,rd,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})

    local cur,max = shipFormationVoApi:getProductBagAndLimitNum(self.selectedTabIndex)
    self.lb_tips:setString(getlocal("sf_produce_tips",{cur,max}))
    
    local str = self.selectedTabIndex == 1 and getlocal("sf_produce_tab1") or getlocal("sf_produce_tab2")
    local cur1,max1 = shipFormationVoApi:getProductMaxProNum(self.selectedTabIndex)
    self.sc_tips:setString(getlocal("sf_produce_tips3",{cur1,max1,str}))
   
    for key, value in pairs(self.productArr) do
        if self.state ~= 6 then
            self.topNodeLayer:setPositionX(0)
            self.topNodeLayer:setVisible(true)
            local skey = key == 1 and "acPoint" or "exp"
            local pdata = self.productData[3]
            local num = pdata and pdata[skey] or 0
            local pro = num / self.cfg[skey] * 100
            pro = pro > 100 and 100 or pro
            local rnum = num > self.cfg[skey] and self.cfg[skey] or num
            local tkey = getlocal("sf_produce_" .. skey,{math.floor(pro)})
            value.sp_pro:setPercentage(pro)
            value.lb_pro:setString(tkey .. "%")
            value.eff_max:setVisible(pro >= 100)
        else
            self.topNodeLayer:setPositionX(999)
            self.topNodeLayer:setVisible(false)
        end
    end

    if self.state == 5 then     --会议中
        self.needRefresh = true
        self.lb_time:setVisible(true)
        if self.selectedTabIndex == 1 then
            self.eff_hycx_ls:setVisible(true)
        else
            self.eff_hycx_cs:setVisible(true)
        end
    else
        self.needRefresh = false
        self.lb_time:setVisible(false)

        self.eff_hycx_ls:setVisible(false)
        self.eff_hycx_cs:setVisible(false)
    end

    self.zbLb:setString(getlocal("sf_produce_btn_state" .. self.state))
    if self.state == 6 or self.state == 5 then
        self.zbBtn:setEnabled(false)
    else
        self.zbBtn:setEnabled(true)
    end
    self.pro_dz:setVisible(self.state ~= 6)
    self.pro_dz:setPositionX(self.state ~= 6 and G_SW /2 or 999)
    self.sc_tips:setVisible(self.state ~= 6)
end

function shipFMProduceDialog:clickBtnBack()

    local able,str = shipFormationVoApi:checkProduct(self.selectedTabIndex)
    if able then
        G_showTipsDialog(str)
        return 
    end
    local function resetfunc()
        G_showTipsDialog(getlocal("sf_produce_btn_tips" .. self.state,{getlocal("sf_produce_tab" ..self.selectedTabIndex)}))
        if self.state == 4 then
            if self.selectedTabIndex == 1 then
                G_addOneEff(self.midBg, ccp(320,570), 10, "sf_produce_eff_ls_wc_", {isOne = true,scale = 2,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            else
                G_addOneEff(self.midBg, ccp(320,570), 10, "sf_produce_eff_cs_wc_", {isOne = true,scale = 2,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
        self:updateView()
    end
    shipFormationVoApi:shipFormationPsroduce(self.selectedTabIndex,self.state,resetfunc)
end

function shipFMProduceDialog:tick()
    if self.needRefresh == true then
        if self.lb_time and tolua.cast(self.lb_time, "CCLabelTTF") then
            local time = self.productData[4] - base.serverTime
            if time > 0 then
                self.lb_time:setString(getlocal("sf_produce_time", {GetTimeStrForFleetSlot(time)}))
            else
                self.eff_hycx_ls:setVisible(false)
                self.eff_hycx_cs:setVisible(false)
                self.needRefresh = false
                self:updateView()
            end
        end
    end
end

function shipFMProduceDialog:doSendOnClose()
    eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "refreshRed"})
end

function shipFMProduceDialog:dispose()
    self.needRefresh = false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    -- eventDispatcher:removeEventListener("shipFormation.ChangeGem",self.dialogListener)
end




