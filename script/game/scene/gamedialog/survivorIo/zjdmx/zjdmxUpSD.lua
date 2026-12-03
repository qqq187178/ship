zjdmxUpSD=newSmallDialog:new()

function zjdmxUpSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.needRefresh = true
    self.rateLbArr = {}
	return nc
end

function zjdmxUpSD:initOtherParams(params)

end

function zjdmxUpSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local mw,mh = 554,738
    self.cfg = zjdmxVoApi:getCfg()

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH - 224), "zjdmx_panel_bkg2.png", CCRect(5,5, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,1)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("zjdmx_up_box_title"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end

    local sp_gl = G_addSp(bg,ccp(34,G_getH(bg) - 48),"zjdmx_up_pjgld.png",{anchorCcp = ccp(0,1)})
    local lb_gl = G_addWrapLb(sp_gl,ccp(14,G_getH(sp_gl) / 2),getlocal("ac_lhlj_up_gl_pj"),G_getLS(20,18),113, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})

    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local tleft = G_addSp(bg,ccp(34,mh - 89),"zjdmx_level_left.png",{anchorCcp = ccp(0,1)})

    local tlb = G_addWrapLb(tleft,getCenterPoint(tleft),getlocal("current_level_2") .. "lv.1" ,G_getLS(18,16),G_getW(tleft), {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.curLevel = tlb
    local tright = G_addSp(bg,ccp(324,G_getPy(tleft)),"zjdmx_level_right.png",{anchorCcp = ccp(0,1)})

    local trb = G_addWrapLb(tright,getCenterPoint(tright),getlocal("nextLevelStr") .. "lv.1"  ,G_getLS(18,16),G_getW(tright), {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.nextLevel = trb

    local px = {34,324}
    local colorCfg = {ccc3(151,155,160),ccc3(108,182,145),ccc3(112,156,200),ccc3(146,125,187),ccc3(211,145,102),ccc3(205,179,109),ccc3(203,124,110),ccc3(112,185,200),}
    for i = 1, 7 do
        local y = mh - (i - 1) * 41 - 143 - 36
        local left = G_addLayerColor(bg,ccp(px[1],y),{size = CCSizeMake(286,36),color = colorCfg[i]})
        local l_lb = G_addLb(left, getCenterPoint(left),"65.5%",16,{fColor = ccc3(37,57,64),anchorCcp = ccp(0.5,0.5)})
        
        local right = G_addLayerColor(bg,ccp(px[2],y),{size = CCSizeMake(196,36),color = colorCfg[i]})
        local r_lb = G_addLb(right, getCenterPoint(right),"65.5%",16,{fColor = ccc3(37,57,64),anchorCcp = ccp(0.5,0.5)})
        self.rateLbArr[i] = {[1] = l_lb, [2] = r_lb}
    end
   
    local upFunc = function()
        self:upBoxFunc()
    end
    local up_btn = G_addSp(bg,ccp(mw / 2,37),"ac_lhlj_btn_yellow.png",{callFun = upFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local up_title = G_addWrapLb(up_btn,getCenterPoint(up_btn),getlocal("accelerateBuild"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    self.up_title = up_title
    self.up_btn = up_btn
    local addUpFunc = function()
        
    end

    --升级
    local upNode = G_addNode(up_btn,ccp(0,G_getH(up_btn)),{size = CCSizeMake(190,40), anchorCcp = ccp(0,0)})
    local up_prop = G_addSp(upNode,ccp(30,20),"zjdmx_item_p2.png",{scale = 0.4,anchorCcp = ccp(0,0.5)})
    local up_lb = G_addLb(upNode,ccp(G_getW(upNode) / 2 + 30,20),1,20,{fColor = G_ColorBlack,anchorCcp = ccp(0.5,0.5)})
    -- local up_add = G_addSp(upNode,ccp(G_getW(upNode),20),"ac_lhlj_prop_add2.png",{callFun = addUpFunc,layerNum =self.layerNum,anchorCcp = ccp(1,0.5)})
    self.up_lb = up_lb
    self.upNode = upNode

    local addjsFunc = function()

    end
    --加速
    local jsNode = G_addNode(up_btn,ccp(0,G_getH(up_btn)),{size = CCSizeMake(190,40), anchorCcp = ccp(0,0)})
    local js_prop = G_addSp(jsNode,ccp(30,20),"zjdmx_item_p3.png",{scale = 0.4,anchorCcp = ccp(0,0.5)})
    local js_lb = G_addLb(jsNode,ccp(G_getW(jsNode) / 2 + 30,20),1,20,{fColor = G_ColorBlack,anchorCcp = ccp(0.5,0.5)})
    -- local js_add = G_addSp(jsNode,ccp(G_getW(jsNode),20),"ac_lhlj_prop_add2.png",{callFun = addjsFunc,layerNum =self.layerNum,anchorCcp = ccp(1,0.5)})
    self.js_lb = js_lb
    self.jsNode = jsNode


    local function dialogListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) then
            if data.type == "box.speed" then            
               self:refreshView()
            end
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("zjdmx.message",self.dialogListener)


    self:refreshView()
end

function zjdmxUpSD:refreshUpData()
    self.vo = zjdmxVoApi:getVo()
    local cfg = zjdmxVoApi:getCfg()

    local nextboxlvcfg = nil
    if self.vo.boxlv >= cfg.maxboxlv then
        nextboxlvcfg = cfg.boxlv[self.vo.boxlv]
    else
        nextboxlvcfg = cfg.boxlv[self.vo.boxlv + 1]
    end
    self.nextboxlvcfg = nextboxlvcfg
    self.curboxlvcfg = cfg.boxlv[self.vo.boxlv]
end

function zjdmxUpSD:createPropNode()
    if self.conbg then
        self.conbg:removeFromParentAndCleanup(true)
        self.conbg = nil
    end

    --宝箱
    local mw,mh = 554,738
    local size = CCSizeMake(514,123)
    local conbg = G_addSp(self.bg, ccp(mw / 2,mh - 460), "zjdmx_level_info_bkg.png", {anchorCcp = ccp(0.5,1)})
    local zcc = G_addSp(conbg,ccp(25,G_getH(conbg) - 3),"ac_lhlj_up_zcc.png",{anchorCcp = ccp(0,1)})
    self.conbg = conbg
    
    local proNode = G_addNode(conbg,ccp(130,0),{size = CCSizeMake(0,0), anchorCcp = ccp(0,0)})
    local boxLv_sp = G_addSp(proNode,ccp(0,size.height / 2 - 3),"ac_lhlj_box_level_f.png",{anchorCcp = ccp(0,0.5)})
    local boxLv_lb = G_addLb(boxLv_sp,ccp(G_getW(boxLv_sp) /2,G_getH(boxLv_sp) - 7),self.vo.boxlv,22,{fColor = ccc3(37,57,64),anchorCcp = ccp(0.5,1)})

    local sc = 41
    local md = 64 + 3
    local mW = G_getW(boxLv_sp)
    local lvup = self.nextboxlvcfg.lvup
    local mid = 110 + 384 / 2
    for i = 1, lvup do
        local x = (i - 1) * md + sc
        local p_sp = G_addSp(proNode,ccp(x,size.height / 2),"ac_lhlj_box_up_pro1.png",{anchorCcp = ccp(0,0.5)})
        local p_sel = G_addSp(proNode,ccp(x,size.height / 2),"ac_lhlj_box_up_pro2.png",{anchorCcp = ccp(0,0.5)})
        if self.vo.boxup < i then
            p_sel:setVisible(false)
        end
        mW = mW + G_getW(p_sp)
    end
    proNode:setContentSize(CCSize(mW,size.height))
    proNode:setAnchorPoint(ccp(0.5,0.5))
    proNode:setPosition(mid,size.height / 2)
    -- G_addLayerColor(proNode,ccp(0,0),{size = proNode:getContentSize(),color = ccc3(255,0,0)})
    self.proNode = proNode

    --剩余时间
    -- self.lastTime = G_addLb(conbg, ccp(mid - 20, size.height / 2), getlocal("ac_lhlj_upgraetime_new", {GetTimeStrForFleetSlot(self.vo.boxup_et - base.serverTime)}), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorBlack})

    self.lastTime = G_addWrapLb(conbg,ccp(mid - 20, size.height / 2),getlocal("ac_lhlj_upgraetime_new", {GetTimeStrForFleetSlot(self.vo.boxup_et - base.serverTime)}),G_getLS(20,18),400, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor = G_ColorBlack})


    self.max_lb = G_addLb(conbg, ccp(mid - 20, size.height / 2), getlocal("forces_up_max_level"), G_getLS(24, 22), {anchorCcp = ccp(0.5,0.5)})
end

--1 够买升级进度 2升级 3 加速 4已满级
function zjdmxUpSD:refreshView()
    self:refreshUpData()
    --宝箱
    self:createPropNode()

    local state = zjdmxVoApi:getBoxUpState()
    self.max_lb:setVisible(state == 4)
   
    self.needRefresh = state == 3 and true or false
    self.proNode:setVisible(state == 1 or state == 2)
    self.lastTime:setVisible(state == 3)
    self.jsNode:setVisible(state == 3)
    self.upNode:setVisible(state == 1)
    self.up_btn:setVisible(state ~= 4) 

    local str =""
    if state == 1 or state == 2 then
        str = getlocal("upgradeBuild")
    elseif state == 3 then
        str = getlocal("accelerateBuild")
    end
    self.up_title:setString(str)

    self.js_lb:setString(zjdmxVoApi:getResourceNum("p3"))
    self.up_lb:setString(self.nextboxlvcfg.p2)

    self.curLevel:setString(getlocal("current_level_2") ..": " .. self.vo.boxlv)
    local nextLv = state == 4 and self.vo.boxlv or self.vo.boxlv + 1
    self.nextLevel:setString(getlocal("nextLevelStr") ..": " .. nextLv)

    self:refreshRate()
end

function zjdmxUpSD:refreshRate()
    local state = zjdmxVoApi:getBoxUpState()
    local ra1 =  self.selectglIndex == 1 and self.curboxlvcfg.ra or self.curboxlvcfg.ra2
    local ra2 =  self.selectglIndex == 1 and self.nextboxlvcfg.ra or self.nextboxlvcfg.ra2

    for k, v in pairs(self.rateLbArr) do
        v[1]:setString(string.format("%.2f%%", ra1[k] * 100))
        if state == 4 then  --已经满级
            v[2]:setString("--")
        else
            v[2]:setString(string.format("%.2f%%", ra2[k] * 100))
        end
    end
end

function zjdmxUpSD:upBoxFunc()
    local state = zjdmxVoApi:getBoxUpState()
    if state == 1 then
        self.vo = zjdmxVoApi:getVo()

        if self.vo.boxlv >= self.cfg.maxboxlv then
            do return end
        end

        if self.vo.boxup >= self.nextboxlvcfg.lvup then
            G_showTipsDialog(getlocal("crazytank_upgradefull"))
            do return end
        end

        local cost = self.nextboxlvcfg.p2
        if self.vo.p2 < cost then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal("ac_lhlj_p2_name")}))
            do return end
        end

        zjdmxVoApi:sockRequest("box.buyupgrade", {}, function (...)
            self:refreshView()
        end)
    elseif  state == 2 then
        zjdmxVoApi:sockRequest("box.upgrade", {}, function (...)
            eventDispatcher:dispatchEvent("zjdmx.message", {type = "box.upgrade"})
            self:refreshView()
        end)
    elseif state == 3 then      --加速
        zjdmxVoApi:showBoxSpeedSD(self.layerNum,self)
    end
   
end

function zjdmxUpSD:tick()
    local state = zjdmxVoApi:getBoxUpState()
    if self.needRefresh and state == 3 then
        if self.lastTime and tolua.cast(self.lastTime, "CCLabelTTF") then
            self.lastTime:setString(getlocal("ac_lhlj_upgraetime_new", {GetTimeStrForFleetSlot(self.vo.boxup_et - base.serverTime)}))
        end
    elseif state == 3 then
        self.needRefresh = false
        zjdmxVoApi:sockRequest("get", {}, function (...)
            self:refreshView()
        end)
    end
end


function zjdmxUpSD:dispose()
    self.needRefresh = false
    G_rj("public/acLhlj/ac_lhlj_box_up_bg.png")

    if self.dialogListener then
        eventDispatcher:removeEventListener("zjdmx.message",self.dialogListener)
        self.dialogListener = nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    
end




