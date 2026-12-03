shipFormationPointSD=newSmallDialog:new()

function shipFormationPointSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 420
    nc.needRefresh = true
    self.bkg = "newUI_bkg26.png"
    self.closeBtnPic = "newUI_closeBtn4.png"
    self.bgRect = CCRect(268, 50, 1, 1)
	return nc
end

function shipFormationPointSD:initOtherParams(params)
    self.pointId = params.pointId
    self.shipId = params.shipId
    self.planId = params.planId

    self.type = 1   --未激活
    local state,gemId = shipFormationVoApi:checkPointActive(self.shipId,self.planId,self.pointId)
    local cfg = shipFormationVoApi:getPointCfg(self.shipId,self.pointId)
    self.gemId = gemId
    self.pointCfg = cfg

    if state then   --已激活
        self.type = 2
        if gemId then   --已经镶嵌宝石
            self.type = 3
            self.gdata = shipFormationVoApi:getGemData(gemId)
        end
    end
    if self.type == 3 then
        self.dialogHeight = 450
    end
end

function shipFormationPointSD:initContent()
    local mW,mH = self.dialogWidth,self.dialogHeight
    self.contentbg = G_addSp(self.bgLayer,ccp(mW / 2,mH - 55),"ship_fm_dwxg_f.png",{anchorCcp = ccp(0.5,1)})
    self:initAttr()
    if self.type == 1 or self.type == 2 then    --激活或者镶嵌宝石
        self:initNoInlayGem()
    else                
        self:initInlayGem()                     --调整宝石
    end
end

--初始属性
function shipFormationPointSD:initAttr()
    local nodeH = 90
    local str1,color1 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,self.pointId,1)
    local str2,color2 = shipFormationVoApi:getAttrDesc(self.shipId,self.planId,self.pointId,2)
    local title1 = G_addWrapLb(self.contentbg,ccp(180,G_getH(self.contentbg) - 33),getlocal("ship_formation_attr_title1"),G_getLS(20,16),180, {anchorCcp=ccp(1,1), lbType="right", childNum=1})
    
    local text1 = G_addLabelView(self.contentbg, self.layerNum, ccp(G_getPx(title1) + 5,G_getPy(title1) - nodeH - 2), CCSizeMake(320,nodeH), str1, {verticalTextAlignment = kCCVerticalTextAlignmentTop, anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=color1, childNum=3, lbType="left"})
    
    local title2 = G_addWrapLb(self.contentbg,ccp(G_getPx(title1),G_getPy(text1)-5),getlocal("ship_formation_attr_title2"),G_getLS(20,16),180, {anchorCcp=ccp(1,1), lbType="right", childNum=1})

    local text2 = G_addLabelView(self.contentbg, self.layerNum, ccp(G_getPx(text1),G_getPy(title2)- nodeH - 2), CCSizeMake(320,nodeH), str2, {verticalTextAlignment = kCCVerticalTextAlignmentTop, anchorCcp = ccp(0,1), fontsize=G_getLS(18,16), fColor=color2, childNum=3, lbType="left"})

    self.title2 = title2
    self.text2 = text2
end

--未镶嵌宝石 或者未激活
function shipFormationPointSD:initNoInlayGem()
    -- local lightNeed={shipFormation={{p1=1,index=1},{p3=100,index=2}}}
    local able = true
    local ableCost = false
    local bstr = getlocal("ship_formation_point_btn1")
    local rd = FormatItem(self.pointCfg.lightNeed,nil,true)
    
    if not self.pointCfg.inlaySkill then
        self.title2:setVisible(false)
        self.text2:setVisible(false)
    end

    if self.type == 1 then --激活
        local sw = 50
        local size = 0
        local offsetX = SizeOfTable(rd) == 2 and 0 or 0
        local proNode = G_addNode(self.bgLayer, ccp(G_SW / 2,69), {anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(rd) do
            local num = shipFormationVoApi:getPropNum(v.key)
            local item = G_addItem(proNode,self.layerNum,ccp(size,0),sw,v,{isNoBg = true,anchorCcp = ccp(0,0)})
            local proLb = G_addLb(proNode, ccp(G_getPx(item) + sw, G_getPy(item) + 12),v.num,18,{anchorCcp = ccp(0,0)})
            if num < v.num then
                able = false
                proLb:setColor(G_ColorRed)
            end
            size = (sw * k) + G_getW(proLb) + offsetX
        end
        proNode:setContentSize(CCSizeMake(size,1))
        proNode:setPositionX(self.dialogWidth*0.5)

        -- local num1 = shipFormationVoApi:getPropNum(rd[1].key)
        -- local item1 = G_addItem(node,self.layerNum,ccp(0,0),50,rd[1],{isNoBg = true,anchorCcp = ccp(0,0)})
        -- local proLb1 = G_addLb(node, ccp(G_getPx(item1) + 29 , G_getPy(item1)),rd[1].num,18,{anchorCcp = ccp(0,0.5)})
        -- if num1 < rd[1].num then
        --     able = false
        --     proLb1:setColor(G_ColorRed)
        -- end

        -- local num2 = shipFormationVoApi:getPropNum(rd[2].key)
        -- local item2 = G_addItem(node,self.layerNum,ccp(G_getPx(proLb1) + 50,G_getPy(item1)),50,rd[2],{isNoBg = true,anchorCcp = ccp(0.5,0.5)})
        -- local proLb2 = G_addLb(node, ccp(G_getPx(item2) + 29 , G_getPy(item1)),rd[2].num,18,{anchorCcp = ccp(0,0.5)})
        -- if num2 < rd[2].num then
        --     able = false
        --     proLb2:setColor(G_ColorRed)
        -- end
        --如果还有激活点可用 免费
        local isFree = shipFormationVoApi:activePointIsFree(self.shipId,self.planId,self.pointCfg.tType)
        if isFree then
            able = true
            ableCost = true
        end
        if ableCost then
            -- item2:setVisible(false)
            -- proLb2:setVisible(false)
            -- item1:setVisible(false)
            -- proLb1:setVisible(false)
            proNode:setVisible(false)
        end
        

    elseif self.type == 2 then --镶嵌宝石
        able = true
        if self.pointCfg.inlaySkill then
            bstr = getlocal("ship_formation_point_btn2")
            local point2 = G_addSp(self.bgLayer,ccp(230,110),"ship_fm_point2.png",{anchorCcp = ccp(0.5,0.5)})
            local tips2 = G_addLb(self.bgLayer, ccp(G_getPx(point2) + 32 , G_getPy(point2)),getlocal("ship_formation_point_tips"),18,{anchorCcp = ccp(0,0.5)})
        else    --不能镶嵌宝石
            self.title2:setVisible(false)
            self.text2:setVisible(false)
            bstr = getlocal("confirm")
        end
        
    end

     --激活 or 镶嵌宝石
     local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if self.type == 2 and (not self.pointCfg.inlaySkill) then  --不能镶嵌宝石
            self:close()
        else
            if not able then
                G_showTipsDialog(getlocal("ac_wxtm_lb3"))
                do return end
            end
          
            if self.dataTb.okBack then
                self.dataTb.okBack(self.pointCfg.tType)
            end
            self:close()
        end
    end

    local btn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth / 2,27),bstr,"newUI_btn5.png","newUI_btn5.png",clickBtn,{anchorCcp = ccp(0.5,0)})
    btn:setEnabled(able)
end

--已镶嵌宝石
function shipFormationPointSD:initInlayGem()
    --卸下
    local function clickBtn1()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local buyCall = function()
            local function socketCallback(fn, data)
                self:close()
            end
            shipFormationVoApi:shipFormationOperation(self.shipId,self.planId,self.pointId,nil,socketCallback)
        end
       
        smallDialog:showSureAndCancle("graybg", 
                CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                CCRect(168, 86, 10, 10), buyCall, 
                getlocal("dialog_title_prompt"),  
                getlocal("shipformation_xz_gem_tips"), nil, self.layerNum + 1, nil, nil,nil) 
    end
    local btn1= G_addBtn(self.bgLayer,self.layerNum,ccp(105,27),getlocal("ship_formation_point_btn3"),"newUI_btn6.png","newUI_btn6.png",clickBtn1,{anchorCcp = ccp(0.5,0)})

    --调整
    local function clickBtn2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.dataTb.okBack then
            self.dataTb.okBack()
        end
        self:close()
    end

    local btn2= G_addBtn(self.bgLayer,self.layerNum,ccp(270,27),getlocal("ship_formation_point_btn4"),"newUI_btn4.png","newUI_btn4.png",clickBtn2,{anchorCcp = ccp(0.5,0)})

    local function clickBtn3()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "move",tid = self.pointId,gdata = self.gdata})
        self:close()
    end
    --转移
    local btn3 = G_addBtn(self.bgLayer,self.layerNum,ccp(435,27),getlocal("ship_formation_point_btn5"),"newUI_btn5.png","newUI_btn5.png",clickBtn3,{anchorCcp = ccp(0.5,0)})
    
    local point2 = G_addSp(self.bgLayer,ccp(220,140),"ship_fm_point2.png",{anchorCcp = ccp(0.5,0.5)})
    local img = "shipFormation_" ..self.gdata[1] .."_sicon.png"
    local gem = G_addSp(point2,getCenterPoint(point2),img,{anchorCcp = ccp(0.5,0.5)})
    local tips2 = G_addLb(self.bgLayer, ccp(G_getPx(point2) + 32 , G_getPy(point2)),getlocal("shipFormation_"..self.gdata[1].."_name"),18,{anchorCcp = ccp(0,0.5)})

    --耐久
    self.gemTime = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,G_getPy(tips2) - 35),"耐久：30:30:30",G_getLS(20,16),G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    
    local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata)
    self.gemTime:setString(timeTickStr)
end

function shipFormationPointSD:tick()
    if self.needRefresh == true then
        if self.gemTime and tolua.cast(self.gemTime, "CCLabelTTF") then
            local timeTickStr,nowDay = shipFormationVoApi:getGemTime(self.gdata)
            if nowDay > 0 then
                self.gemTime:setString(timeTickStr)
            end
        end
    end
end

function shipFormationPointSD:dispose()
    self.needRefresh = false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end



