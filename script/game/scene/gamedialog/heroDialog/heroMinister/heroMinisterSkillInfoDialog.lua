heroMinisterSkillInfoDialog=smallDialog:new()

function heroMinisterSkillInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- isShow 是否是纯展示，不显示各种按钮
function heroMinisterSkillInfoDialog:init(layerNum, skillId, callBack, mid, isShow)
    local strHeight2 = G_getLS(40,25)
    self.layerNum=layerNum
    self.callBack=callBack
    self.skillId=skillId
    self.mid=mid
    self.isShow=isShow
    local skillMid=heroMinisterVoApi:getSkillTb()[skillId]
    if skillMid and skillMid[2] and skillMid[2]~="0" then
        self.vo=heroMinisterVoApi:getMinisterVoByMid(skillMid[2])
    end

    if isShow==true then
        self.vo=nil
    end

    self.isTouch=true
    self.isUseAmi=true

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 2, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.thisW=540
    self.thisH=550
    if self.vo==nil then
        self.thisH=400
    end
    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-12))
    self.bgLayer:addChild(closeBtn)

    local titleLb=GetTTFLabelWrap(getlocal("heroMiniSter_lb19"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-22)
    dialogBg:addChild(titleLb,2)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    G_addSp(dialogBg, ccp(self.thisW*0.5, self.thisH-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})

    self:show()

    local skillInfo=heroMinisterVoApi:getBuffInfo(skillId, self.vo)
    self.tvW=self.bgSize.width
    self.tvH=self.bgSize.height-80
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:showInfo(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

-- 下一级效果
function heroMinisterSkillInfoDialog:showNextLv(cell, skillInfo)
    local sp1=G_addScale9Sp(cell, ccp(self.thisW*0.5, self.tvH-160), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-20, 120), {anchorCcp=ccp(0.5,1), childNum=0} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("heroMiniSter_lb1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local descLb2=G_addWrapLb(sp1, ccp(30, 50), skillInfo.nextLvDesc, G_getLS(22,16), G_getW(sp1)-60, {anchorCcp=ccp(0,0.5), lbType="center"})
    
end

function heroMinisterSkillInfoDialog:showInfo(cell,idx,cellH)
    local skillInfo=heroMinisterVoApi:getBuffInfo(self.skillId, self.vo)
    local iconW=100
    local cfg=ministerCfg.buffEffectList[skillInfo.buffId]
    local tfIcon=cfg.icon
    local iconbg="minister_skill_bkg"..cfg.attrType..".png"
    local lx=35+iconW*0.5
    local ly=self.tvH
    G_addSp(cell, ccp(lx, ly), iconbg, {anchorCcp=ccp(0.5,1)})
    local icon=G_addSp(cell, ccp(lx, ly), tfIcon, {anchorCcp=ccp(0.5,1)})
    icon:setScale(iconW/G_getW(icon))
    local lvLb=G_addLb(cell, ccp(lx, ly-iconW-20), G_LV()..skillInfo.skillLv, 22, {anchorCcp=ccp(0.5,0)})

    local descStr=skillInfo.desc
    if self.vo==nil and base.harmonyversion==1 then
        descStr=skillInfo.desc3
    end
    local nameLb=G_addWrapLb(cell, ccp(50+iconW+10, G_getPy(icon)), skillInfo.name, G_getLS(22,16), 320, {anchorCcp=ccp(0,1), lbType="left"})
    local descLb=G_addWrapLb(cell, ccp(50+iconW+10, G_getPy(icon)-40), descStr, G_getLS(22,16), 360, {anchorCcp=ccp(0,1)})
    local descLb2=G_addWrapLb(cell, ccp(50+iconW+10, G_getPy(icon)-80), skillInfo.desc2, G_getLS(22,16), 360, {anchorCcp=ccp(0,1), fColor=G_ColorYellowPro})
    local qdNum=heroMinisterVoApi:getQD(self.skillId, 4)
    local qdLb=G_addLb(cell, ccp(50+iconW+10, G_getPy(descLb2)-G_getH(descLb2)-5), getlocal("alliance_boss_degree", {qdNum}), G_getLS(20,16), {anchorCcp=ccp(0,1), fColor=G_ColorYellowPro})

    if skillInfo.skillLv<ministerCfg.skillMaxLv and self.vo then
        self:showNextLv(cell, skillInfo)
    else
        descLb2:setString("")
    end

    if self.isShow==true then
        local function sureFun( ... )
            self:close()
        end
        G_addBtn(self.bgLayer, self.layerNum+1, ccp(self.bgSize.width*0.5, 10), getlocal("confirm"), "minister_btn1.png", "minister_btn2.png", sureFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
        return
    end

    local curLv=skillInfo.skillLv
    local maxLv=ministerCfg.skillMaxLv
    local canLv=curLv<maxLv
    local sx1=self.bgSize.width*0.5
    local sx2=self.bgSize.width*0.7
    if skillInfo.isHas==false then -- 1未拥有（合成）
        self:initBtn_hc(cell, skillInfo)
    elseif skillInfo.isUse==true then -- 2已经装备的技能（升级/遗忘/当前谁拥有）
        if canLv then
            self:initBtn_levelUp(cell, skillInfo)
            self:initBtn_yw(cell, sx2, skillInfo)
        else
            self:initBtn_yw(cell, sx1, skillInfo)
        end
    else -- 3未装备已拥有（选择）
        if self.mid then
            self:initBtn_select(cell, sx1, skillInfo)
        end
    end

end

-- 选择技能
function heroMinisterSkillInfoDialog:initBtn_select(cell, sx, skillInfo)
    local function selectFun(a,b,tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:updateUI()

                if self.callBack then
                    self.callBack()
                end
                self:close()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb58"),28,nil,nil)
            end
        end
        
        local function sureFun()
            socketHelper:minister_set(self.mid, self.skillId, nil, getDataback)
        end

        local ministerInfo=heroMinisterVoApi:getMinisterTb()[self.mid]
        if ministerInfo and ministerInfo[3]~="0" then
            local return_zy,return_exp=heroMinisterVoApi:getSkillReturn(skillInfo.eid, skillInfo.skillLv)
            local tipStr=getlocal("heroMiniSter_lb40", {return_zy, return_exp})
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        else
            sureFun()
        end
    end
    local btn=G_addBtn(cell, self.layerNum, ccp(sx,30), getlocal("heroMiniSter_lb13"), "newUI_btn5.png", "newUI_btn5.png", selectFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
end

-- 升级技能
function heroMinisterSkillInfoDialog:initBtn_levelUp(cell, skillInfo)
    local hasNum=skillInfo.hasNum_sp
    local maxNum=skillInfo.maxNum_sp_lv
    local hasNum_exp=skillInfo.hasNum_exp
    local maxNum_exp=skillInfo.maxNum_exp_lv

    local sx=self.bgSize.width*0.3
    G_addSp(cell, ccp(sx-15, 106), "minister_sp_small.png", { anchorCcp=ccp(1,0.5)})
    local numLb=G_addLb(cell, ccp(sx-15, 106), FormatNumber(hasNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5)})

    G_addSp(cell, ccp(sx-15, 140), "minister_prop_p2.png", { anchorCcp=ccp(1,0.5), scale=0.35})
    local numLb_exp=G_addLb(cell, ccp(sx-15, 140), FormatNumber(hasNum_exp).."/"..FormatNumber(maxNum_exp), 20, {anchorCcp=ccp(0,0.5)})

    local function levelUpFun(a,b,tag)
        print("lv")
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:updateUI()

                if self.callBack then
                    self.callBack()
                end

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb57"),28,nil,nil)
            end
        end
        socketHelper:minister_skill(self.skillId, getDataback)
    end
    local btn=G_addBtn(cell, self.layerNum, ccp(sx,30), getlocal("heroMiniSter_lb9"), "newUI_btn5.png", "newUI_btn5.png", levelUpFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    if hasNum<maxNum then
        numLb:setColor(G_ColorRed)
        btn:setEnabled(false)
    end
    if hasNum_exp<maxNum_exp then
        numLb_exp:setColor(G_ColorRed)
        btn:setEnabled(false)
    end
end

-- 遗忘技能
function heroMinisterSkillInfoDialog:initBtn_yw(cell, sx, skillInfo)
    local function ywFun(a,b,tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:updateUI()

                if self.callBack then
                    self.callBack()
                end
                self:close()

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb55"),28,nil,nil)
            end
        end
        local function sureFun( ... )
            socketHelper:minister_unset(self.skillId, nil, getDataback)
        end

        local return_zy,return_exp=heroMinisterVoApi:getSkillReturn(skillInfo.eid, skillInfo.skillLv)
        local tipStr=getlocal("heroMiniSter_lb39", {return_zy, return_exp})
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    local btn=G_addBtn(cell, self.layerNum, ccp(sx,30), getlocal("heroMiniSter_lb14"), "newUI_btn4.png", "newUI_btn4.png", ywFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    local curSkillInfo=heroMinisterVoApi:getSkillTb()[skillId]
    if curSkillInfo and curSkillInfo[1]~=self.mid then
        local lbw=280
        local ministerName=getlocal(ministerCfg.ministerList[self.mid].name)
        G_addWrapLb(cell, ccp(sx-lbw*0.5, 110), getlocal("heroMiniSter_lb41",{ministerName}), G_getLS(20,18), lbw, {anchorCcp=ccp(0, 0), lbType="center"})
    end
end

-- 合成技能
function heroMinisterSkillInfoDialog:initBtn_hc(cell, skillInfo)
    local hasNum=skillInfo.hasNum_sp
    local maxNum=skillInfo.maxNum_hc

    local sx=self.bgSize.width*0.5
    G_addSp(cell, ccp(sx-10, 106), "minister_sp_small.png", { anchorCcp=ccp(1,0.5)})
    local numLb=G_addLb(cell, ccp(sx-10, 106), FormatNumber(hasNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5)})

    local function hcFun(a,b,tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:updateUI()

                if self.callBack then
                    self.callBack()
                end

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb56"),28,nil,nil)
            end
        end
        socketHelper:minister_skill(self.skillId, getDataback)
    end
    local btn=G_addBtn(cell, self.layerNum, ccp(sx,30), getlocal("heroMiniSter_lb38"), "newUI_btn4.png", "newUI_btn4.png", hcFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    if hasNum<maxNum then
        numLb:setColor(G_ColorRed)
        btn:setEnabled(false)
    end
end

function heroMinisterSkillInfoDialog:updateUI()
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterSkillInfoDialog:dispose()
end
