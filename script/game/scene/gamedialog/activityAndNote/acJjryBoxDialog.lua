acJjryBoxDialog=newSmallDialog:new()

function acJjryBoxDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.boxDataArr = {}
    self.bkg = "BlackBg.png"
    self.bkgRect = CCRect(2,2,2,2)
	return nc
end

function acJjryBoxDialog:initContent()

    self.vo = acJjryVoApi:getAcVo()
    self.bgLayer:setOpacity(120)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    local str = "public/acJjry/ac_jjry_box_pop_f.png"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_box_pop_f_v" ..self.vo.appear .. ".png"
    end
    local floor = G_addSp_noPlist(self.bgLayer, str, ccp(G_SW / 2,G_SH-469), {layerNum = self.layerNum,anchorCcp=ccp(0.5,0.5)})
    local titleLb = G_addWrapLb(floor,G_getPosByParentCenter(floor,ccp(0,241)),getlocal("ac_jjry_box_title"),G_getLS(22,18),G_SW,{anchorCcp=ccp(0.5, 0.5),lbType="center",})

    local boxArr = {
        {floor = "ac_jjry_box_f_l.png",ipos = ccp(101,321)},
        {floor = "ac_jjry_box_f_z.png",ipos = ccp(103,316.5)},
        {floor = "ac_jjry_box_f_j.png",ipos = ccp(110,322.5)},
    }

    local sx = 108
    local mid = 213

    local function clickFunc(f1,f2,tag)
        -- body
        self:showRewardDialog(tag)
    end

    local bW,bH = 208,429
    local gift2List = self.vo.acCfg.gift2List
    for key, value in pairs(gift2List) do
        local cfg = boxArr[key]
        local x = sx + (key - 1) * mid
        local node = G_addNode(self.bgLayer,ccp(x,G_SH - 471),{anchorCcp=ccp(0.5,0.5)})
        node:setContentSize(CCSizeMake(bW,bH)) -- 104 214.5
        
        local floor = G_addSp(node,ccp(104,214.5),cfg.floor,{anchorCcp=ccp(0.5,0.5)})

        local fdj = G_addSp(node,G_getPosByParentCenter(node,ccp(79,43.5)),"ac_jjry_box_check.png",{layerNum = self.layerNum,touchNum = 20,tag = key,callFun = clickFunc,anchorCcp=ccp(0.5,0.5)})

        local tipsLb = G_addWrapLb(node,ccp(103,409),getlocal("ac_jjry_box_tips"),G_getLS(22,18),bW,{anchorCcp=ccp(0.5, 0.5),lbType="center"})
        
        local icon = G_addSp(node,cfg.ipos,value.pic,{layerNum = self.layerNum,touchNum = 20,tag = key,callFun = clickFunc,anchorCcp=ccp(0.5,0.5)})

        local priceLb = G_addWrapLb(node,ccp(108,251),"",G_getLS(16,14),bW,{anchorCcp=ccp(0.5, 0.5),lbType="center"})

        local zjzLb = G_addWrapLb(node,G_getPosByParentCenter(node,ccp(10.5,13)),getlocal("ac_jjry_box_tips2"),G_getLS(18,16),bW / 2,{anchorCcp=ccp(1, 0.5),lbType="right",})

        local goldIcon = G_addSp(node,G_getPosByParentCenter(node,ccp(16.5,15.5)), "IconGold.png", {scale = 0.65,anchorCcp=ccp(0.5, 0.5), childNum=1})
        
        local goldNum = G_addLb(node,G_getPosByParentCenter(node,ccp(31,15.5)),value.showPrice,G_getLS(18,16),{anchorCcp=ccp(0, 0.5)})

        local proLb = G_addWrapLb(node,G_getPosByParentCenter(node,ccp(0,-36.7)),"",G_getLS(18,16),bW,{anchorCcp=ccp(0.5, 0.5),lbType="center",})

        local function boxFunc(f1,f2,tag)
            self:loginReward(key,tag)
        end

        --进度条
        local proNode = AddProgramTimer(node,ccp(102,106.5),101,102,nil,"ac_jjry_box_prof.png","ac_jjry_box_pro.png",103)
        local proSprite = tolua.cast(node:getChildByTag(101),"CCProgressTimer")
        proSprite:setPercentage(0)
        local proNodeArr = {}
        local pW,pH = G_getW(proNode),G_getH(proNode)
        local size = acJjryVoApi:getBoxNum()
        for i = 1,size do
            local x = pW * (i / size) - 25
            local icon = G_addSp(proNode,ccp(x,pH / 2),"ac_jszlg_box.png",{layerNum = self.layerNum,touchNum = 20,scale = 0.7,tag = key,callFun = clickFunc,anchorCcp=ccp(0.5,0.5)})
            local boxCanEffSp = G_addOneEff(proNode, ccp(x,pH / 2 + 5), 9, "ac_jszlg_canRewardEff_", {scale = 0.7,delay = 0.1, childNum=2,isblend=false, startIdx=0, tag=100})
            local icon_gd = G_addSp(proNode,ccp(x,pH / 2),"ac_jszlg_box.png",{layerNum = self.layerNum,touchNum = 20,childNum=2,scale = 0.7,tag = i,callFun = boxFunc,anchorCcp=ccp(0.5,0.5)})
            icon_gd:setOpacity(0)
            self:createBoxAni(boxCanEffSp)
            local dayLb = G_addLb(proNode,ccp(x,-20),getlocal("ac_qhpd_lb3",{value.loginDays[i]}),G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})
            proNodeArr[i] = {icon_gd = icon_gd,proSprite = proSprite,icon = icon,boxCanEffSp = boxCanEffSp}
        end

        local function getBtnReward(idx)
            self:showRewardDialog(idx)
        end

        local getBtn,getBtnMenu,getBtnLb= G_addBtn(node,self.layerNum + 1,G_getPosByParentCenter(node,ccp(-2,-174.5)),"","newUI_btn4.png","newUI_btn4.png",getBtnReward,{tag = key,anchorCcp = ccp(0.5,0.5)})
        getBtn:setSelectedImage(nil)
        self.boxDataArr[key] = {proSprite = proSprite,getBtnLb = getBtnLb,cfg = value,priceLb = priceLb,proLb = proLb,getBtn = getBtn,proNodeArr = proNodeArr}
    end
    self:updateView()
end

function acJjryBoxDialog:loginReward(idx,day)
    local cfg = self.vo.acCfg.gift2List[idx]
     local num = 0 
    if self.vo.dg and self.vo.dg[idx] then
        num = self.vo.dg[idx]
    end
    if num < cfg.unlock then              --未解锁
        G_showTipsDialog("task_tab3_fb_lab5")
        return 
    end

    local isBuy = acJjryVoApi:checkGiftState(cfg)      --未购买
    if isBuy == 2 then
        G_showTipsDialog(getlocal("ac_jjry_login_reward_tips"))
        return 
    end

    local state = acJjryVoApi:getBoxGiftState(idx,day)  --未达到登录天数
    if state ~= 2 then
        return 
    end

    local function loginRewardCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jjry then
            acJjryVoApi:updateData(sData.data.jjry)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                FormatItem2(sData.data.jjry.reward, true, true)
                G_dadian2("ac_jjry_loginreward_".. idx .. "_" .. day,1)
                local function effEnd()
                    self:updateView()
                    self:refreParentRedPoint()
                end
                local node =  self.boxDataArr[idx].proNodeArr[day].boxCanEffSp
                G_addOneEff(node, getCenterPoint(node), 9, "ac_jszlg_openBoxEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, isOne=true, callBack=effEnd})
            end
        end
    end
    socketHelper:jjry_loginreward(idx,day,loginRewardCallBack)
end

function acJjryBoxDialog:showRewardDialog(idx)
    local params = {
        layerNum = self.layerNum + 5,
        dataTb = {
            idx = idx,
            okFunc = function ()
                self:updateView()
            end,
            parent = self,
        }
    }
    acJjryVoApi:showJjryRewardDialog(params)
end

function acJjryBoxDialog:refreParentRedPoint()
    eventDispatcher:dispatchEvent("jjry.redPoint")
end

function acJjryBoxDialog:updateView()
    for key, value in pairs(self.boxDataArr) do
        local state = acJjryVoApi:checkGiftState(value.cfg)
        if state == 1 then         --1免费 2未购买 3可领取 
            local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
            value.getBtn:setNormalImage(spNormal)
            value.getBtnLb:setString(getlocal("daily_lotto_tip_2"))
        elseif state == 2 then      
            local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn4.png")
            value.getBtn:setNormalImage(spNormal)
            local costStr = acJjryVoApi:getGiftRMB(value.cfg)
            value.getBtnLb:setString(costStr)
        elseif state == 3 then
            local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
            value.getBtn:setNormalImage(spNormal)
            value.getBtnLb:setString(getlocal("aiTroops_lb16"))
        elseif state == 4 then
            local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
            value.getBtn:setNormalImage(spNormal)
            value.getBtn:setEnabled(false)
            value.getBtnLb:setString(getlocal("hasBuy"))
        end
       
        if value.cfg.rechargeCN <= 0 then
            value.priceLb:setString(getlocal("ac_jjry_box_free"))
        else
            local costStr = acJjryVoApi:getGiftRMB(value.cfg)
            value.priceLb:setString(getlocal("ac_jjry_box_price",{costStr}))
        end
        local num = 0 
        if self.vo.dg and self.vo.dg[key] then
            num = self.vo.dg[key]
        end
        local params = {[1] = num,[2] = value.cfg.unlock}

        if num > value.cfg.unlock then
            params[1] = value.cfg.unlock
        end
        if key == 1 then
            value.proLb:setString(getlocal("ac_jjry_box1_tips",params))
        else
            value.proLb:setString(getlocal("ac_jjry_box2_tips",params))
        end

        --宝箱状态
        local max = 0 
        local size = acJjryVoApi:getBoxNum() 
        local bNode = value.proNodeArr
        for i = 1,size do
            local bState =  acJjryVoApi:getBoxGiftState(key,i)
            bNode[i].icon:setVisible(true)
            bNode[i].boxCanEffSp:setVisible(false)
            bNode[i].icon_gd:setVisible(false)
            bNode[i].icon_gd:setPositionX(99993)
            if bState == 1 then  --ac_jszlg_box  ac_jszlg_boxOpen
                local spNormal = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_jszlg_box.png")
                bNode[i].icon:setDisplayFrame(spNormal)
            elseif bState == 2 then
                bNode[i].icon:setVisible(false)
                bNode[i].boxCanEffSp:setVisible(true)
                bNode[i].icon_gd:setVisible(true)
                bNode[i].icon_gd:setPositionX(bNode[i].icon:getPositionX())
            elseif bState == 3 then
                local spNormal = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_jszlg_boxOpen.png")
                bNode[i].icon:setDisplayFrame(spNormal)
            end
            if bState == 2 or bState == 3 then
                if max < i then
                    max = i
                end
            end
        end
        value.proSprite:setPercentage(max / size * 100)
    end
end

function acJjryBoxDialog:createBoxAni(node)
      -- 晃一晃
      local time = 0.11
      local rotate1 = CCRotateTo:create(time, 15)
      local rotate2 = CCRotateTo:create(time, -15)
      local rotate3 = CCRotateTo:create(time, 10)
      local rotate4 = CCRotateTo:create(time, -10)
      local rotate5 = CCRotateTo:create(time, 0)
      local delay = CCDelayTime:create(1)
      local acArr = CCArray:create()
      acArr:addObject(rotate1)
      acArr:addObject(rotate2)
      acArr:addObject(rotate3)
      acArr:addObject(rotate4)
      acArr:addObject(rotate5)
      acArr:addObject(delay)
      local seq = CCSequence:create(acArr)
      local repeatForever = CCRepeatForever:create(seq)
      node:runAction(repeatForever)
      node:setVisible(false)
end

function acJjryBoxDialog:dispose()
    local str = "public/acJjry/ac_jjry_box_pop_f.png"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_box_pop_f_v" ..self.vo.appear .. ".png"
    end
    G_rj(str)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




