acDlsjlDialog=commonDialog:new()

function acDlsjlDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.heroIconArr = {}
    nc.boxNodeArr = {}
    self.isEffEct = false
    G_ap("public/acDlsjl/acDlsjl")    
    G_ap("public/acDlsjl/acDlsjlEffect")    
	return nc
end	

function acDlsjlDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo = acDlsjlVoApi:getAcVo()
    self.signLayer=CCLayer:create()
    self.signLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.signLayer:setPosition(0,0)
    self.bgLayer:addChild(self.signLayer)

    self.topBg = G_addSp(self.signLayer,ccp(G_SW/2,G_SH - 80), "ac_dlsjl_banner.png", {childNum = 1,anchorCcp=ccp(0.5,1)})
    local bgWidth,bgHeight = G_getW(self.topBg),G_getH(self.topBg)

    local cdLb=GetTTFLabelWrap(getlocal("signTotal_cd",{acDlsjlVoApi:getLastTime()}),G_t5,CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	cdLb:setAnchorPoint(ccp(0.5,0.5))
	cdLb:setPosition(ccp(bgWidth/2,bgHeight-29))
	self.topBg:addChild(cdLb)
    cdLb:setTag(21)
    self.cdLb = cdLb


    self.dayList = acDlsjlVoApi:getDayListData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 371 - 95 - 24),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,95 + 24))
    self.signLayer:addChild(self.tv)

    local function drawfunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
       
        if acDlsjlVoApi:isTodaySign() == false then
            local function signCallback()
                self:updateUI(true)
                local curDay = acDlsjlVoApi:getTodayDayIndex()
                G_dadian2("ac_dlsjl_sign_"..curDay, 1)
            end
            acDlsjlVoApi:sign(signCallback)
            do return end
        end
        local function supplementCallBack()
            self:updateUI(true)
            local curDay = acDlsjlVoApi:getTodayDayIndex()
            G_dadian2("ac_dlsjl_sign_"..curDay, 1)
        end
        local function gotoSupplement()
            acDlsjlVoApi:supplement(supplementCallBack)
        end
        local costGems = acDlsjlVoApi:getSupplementCost()
        if costGems>playerVoApi:getGems() then --金币不足
            GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems)
        else 
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoSupplement,getlocal("dialog_title_prompt"),getlocal("signTotal_supplement_remind",{costGems}),nil,self.layerNum+1)
	    end
    end
    local btnPic = "newUI_btn8.png"
    local signBtn ,menu,btnLb = G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW / 2,17),"", btnPic, btnPic, drawfunc, {touchNum = 4,scale = 0.85,anchorCcp=ccp(0.5, 0),childNum = 10})
    self.signBtn = signBtn
    self.signBtnLb = btnLb

    local supplementDayLb=GetTTFLabelWrap(getlocal("signTotal_supplement",{0}),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    supplementDayLb:setAnchorPoint(ccp(0.5,0))
    supplementDayLb:setPosition(ccp(G_VisibleSizeWidth*0.5,85))
    self.bgLayer:addChild(supplementDayLb)
    supplementDayLb:setColor(ccc3(244,135,57))
    self.supplementDayLb = supplementDayLb

    self:initTopNode()
    self:updateUI()
    -- self:showDrawHeroAni(1)

    -- 在初始化tableView后添加以下代码
    local function scrollToCurrentDay()
        -- 添加延迟确保tableView完成布局
        G_DelayTime(self.signLayer, function()
            if self.tv then
                local totalDay = acDlsjlVoApi:getTodayDayIndex()
                local daysPerRow = 5  -- 每行显示5个签到单元
                local cellHeight = 276
                local viewHeight = self.tv:getViewSize().height -- 可视区域高度
                
                local ofsetLine = math.ceil(totalDay/daysPerRow)  - 1
                ofsetLine = ofsetLine >= 6 and 6 or ofsetLine
                local targetY = -(cellHeight * 8) + viewHeight + (ofsetLine * cellHeight)
                
                -- 创建记录点
                local recordPoint = ccp(0, targetY)
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end, 0.1)
    end
    scrollToCurrentDay()
end

function acDlsjlDialog:initTopNode()
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 371)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,95 + 24)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local stepList = acDlsjlVoApi:getAcCfg("stepList")
    local max = stepList[SizeOfTable(stepList)]
    local px,py = 35 + 280,G_getH(self.topBg) - 180
    local proSpr = AddProgramTimer(self.topBg,ccp(px,py),101,102,nil,"ac_dlsjl_proBg.png","ac_dlsjl_pro.png",103)
    self.timerSprite = tolua.cast(self.topBg:getChildByTag(101),"CCProgressTimer")
    self.timerSprite:setPercentage(0)

    local function clickBoxHandler(object, name, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
      
        local function getRewardBack(data)
            self:updateUI()
            self:showDrawHeroAni(tag,data)
            G_dadian2("ac_dlsjl_reward_"..tag, 1)
        end
        local state = acDlsjlVoApi:getBigRewardState(tag)
        --=1未完成 2=可领取 3=已领取
        if state == 2 then
            acDlsjlVoApi:getBigReward(tag,getRewardBack)
        elseif state == 1 then
            local btnTb={{name=getlocal("confirm"),callback=function()end}}
            local sbReward
            local bcfg = acDlsjlVoApi:getBigRewardCfgByIndex(tag)
            sbReward = FormatItem(self.vo.acCfg[bcfg.p],nil,true)
            local titleStr=getlocal("ac_ryml_tab1")
            local desStr=getlocal("database_des1")
            bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,btnTb)
        end 
    end

    local pW,pH = G_getW(proSpr),G_getH(proSpr)
    for key, value in pairs(stepList) do
        local x = pW * (value.d / max.d) --42 
        local jNode = G_addNode(proSpr,ccp(x,15), {anchorCcp = ccp(0.5,0),size = CCSizeMake(84,96),scale = 0.8})
        local jbg = G_addSp(jNode,getCenterPoint(jNode),"ac_dlsjl_jldz.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
        local cp = ccp(G_getCx(jNode),G_getCy(jNode) + 6.5)
        local jqsp = G_addSp(jNode,cp,"ac_dlsjl_jl_bg6.png",{scale = 0.5,anchorCcp = ccp(0.5,0.5)})
        local jicon = G_addSp(jNode,cp,"hero_icon_140.png",{scale = 0.5,anchorCcp = ccp(0.5,0.5)})
        local jsjsp = G_addSp(jNode,cp,"ac_dlsjl_sj.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
        -- local jklsp = G_addSp(jNode,ccp(G_getCx(jNode) + 2,G_getCy(jNode) + 5.5),"ac_dlsjl_jl_get.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
        
        local jklsp = G_addOneEff(jNode,ccp(G_getCx(jNode) + 2,G_getCy(jNode) + 5.5),10,"ac_dlsjl_rd_eff_",{scale = 1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local jylsp = G_addSp(jNode,ccp(G_getPx(jklsp),G_getPy(jklsp)),"ac_dlsjl_jl_ok.png",{touchNum = 4,tag = key,callFun = clickBoxHandler,layerNum = self.layerNum,scale = 1,anchorCcp = ccp(0.5,0.5)})

        local jdaylb = G_addWrapLb(proSpr, ccp(x,-18),getlocal("ac_qhpd_lb3",{value.d}), G_getLS(18,16),G_getW(jNode), {anchorCcp=ccp(0.5,0.5), lbType="center"})
        self.boxNodeArr[key] = 
        {
            day = value.d,jqsp = jqsp,jicon=jicon,jsjsp=jsjsp,jklsp=jklsp,jylsp=jylsp,jdaylb=jdaylb
        }
    end

    local keyStr = "signTotal_days"
    self.hbLb = G_addWrapLb(self.topBg,ccp(G_getW(self.topBg) - 18,G_getH(self.topBg) - 249),getlocal(keyStr,{0}),G_getLS(18,16),300,{fColor = ccc3(227,139,105),anchorCcp=ccp(1,1),lbType = "right",lbTypeV = "top"})
end

function acDlsjlDialog:refreshTv()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acDlsjlDialog:updateUI(refreshTv)
    local max = 0 
    local size = SizeOfTable(self.vo.acCfg.stepList)
    local min,maxDay = acDlsjlVoApi:getDaysCanBigReward()
    local totalDay = acDlsjlVoApi:getSignTotalDays()
    self.hbLb:setString(getlocal("signTotal_days",{totalDay}))

    for key, value in pairs(self.boxNodeArr) do
        local state,nk = acDlsjlVoApi:getBigRewardState(key)
        --可领图标
        value.jklsp:setVisible(state == 2)
        --已领图标
        value.jylsp:setOpacity(state == 3 and 255 or 0)
        --品质背景  没获得时统一用红色
        -- value.jqsp:setVisible(state == 3)
        --随机图标
        value.jsjsp:setVisible(state ~= 3)
        --将领头像
        value.jicon:setVisible(state == 3)

        if state == 3 then
            local rd =  acDlsjlVoApi:getBigRewardPic(nk)
            if SizeOfTable(rd) > 0 then
                G_changeSprite(value.jicon, rd.pic)
                local cfg = heroListCfg[rd.key]
                if cfg and cfg.quality then
                    G_changeSprite(value.jqsp, "ac_dlsjl_jl_bg"..cfg.quality..".png")
                end
            end
        end
        -- if totalDay >= value.day then
        --     if max < key then
        --         max = key
        --     end
        -- end
    end
    self.timerSprite:setPercentage(totalDay / maxDay * 100)


    if acDlsjlVoApi:isTodaySign() == true then
        local days = acDlsjlVoApi:getSupplementDays()
        if days > 0 then
            self.signBtn:setEnabled(true)
            self.signBtnLb:setString(getlocal("signTotal_supplementBtn"))
            self.supplementDayLb:setString(getlocal("signTotal_supplement",{days}))
            self.supplementDayLb:setVisible(true)
        else
            self.signBtnLb:setString(getlocal("activity_sdrl_tab1_signed_btn"))
            self.signBtn:setEnabled(false)
            self.signBtn:setPosition(ccp(0,20))
            self.supplementDayLb:setVisible(false)
        end
    else
        self.signBtnLb:setString(getlocal("signBtn"))
        self.signBtn:setEnabled(true)
        self.supplementDayLb:setVisible(false)
    end

    if acDlsjlVoApi:isDone() then
        self.signBtn:setEnabled(false)
        self.signBtnLb:setString(getlocal("activity_sdrl_tab1_signed_btn"))
    end

    if refreshTv then
        self:refreshTv()
    end
end

function acDlsjlDialog:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 276
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.dayList)==nil)then
            return 0
        end
        return #self.dayList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                return false
            else
                return true
            end
        end
        local cellNode
        local bH = 246
        local cellData = self.dayList[idx + 1]
        if cellData then
            for k, v in pairs(cellData) do
                local x = 15 + (k - 1) * (116 + 8)
                local state = acDlsjlVoApi:getSignState(v.index)
                local ibg = v.isSp and "ac_dlsjl_day_bg2.png" or "ac_dlsjl_day_bg1.png"
                local backSprie =G_addSp(cell, ccp(x,30), ibg, {anchorCcp=ccp(0,0)})

                local idxLb = G_addLb(backSprie,ccp(31,bH - 56),v.index,36,{fColor = ccc3(255,255,255),anchorCcp=ccp(0.5,0)})
                local rd = FormatItem(v.r, nil, true)[1]
                G_addItem(backSprie, self.layerNum, ccp(G_getCx(backSprie),51), 100, rd, {callFun = cellClick,anchorCcp=ccp(0.5,0),touchNum=2,isShowNum=true})
               
                --0 未到时间 1=可签到 2=可补签 3=已签到 
                if state == 1 then
                    local sel =G_addSp(backSprie,getCenterPoint(backSprie), "ac_dlsjl_day_sel.png", {anchorCcp=ccp(0.5,0.5)})
                elseif state == 2 then
                    local bq = G_addSp(backSprie,ccp(G_getCx(backSprie),0), "ac_dlsjl_bq.png", {anchorCcp=ccp(0.5,0)})
                elseif state == 3 then
                    local mask = G_addSp(backSprie,ccp(G_getCx(backSprie),0), "ac_dlsjl_day_mask.png", {anchorCcp=ccp(0.5,0)})
                    local ok = G_addSp(backSprie,ccp(G_getCx(backSprie),0), "ac_dlsjl_day_get.png", {anchorCcp=ccp(0.5,0)})
                end
            end
            -- cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName,tips = tips}
        end
        -- self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acDlsjlDialog:showDrawHeroAni(bIdx,reward)
    if self.heroEffectLayer then
        self.heroEffectLayer:removeAllChildrenWithCleanup(true)
        self.heroEffectLayer = nil
    end
    self.heroEffectLayer = CCLayer:create()
    self.bgLayer:addChild(self.heroEffectLayer,10)

    local function maskfunc()
        self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum)*20-5)
    maskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    maskLayer:setOpacity(200)
    maskLayer:setPosition(ccp(0,0))
    maskLayer:setAnchorPoint(ccp(0,0))
    self.heroEffectLayer:addChild(maskLayer)

    -- local himg = "ac_dlsjl_jl_bg6.png"
    -- local iconImg = "hero_icon_140.png"
    -- local rd =  acDlsjlVoApi:getBigRewardPic(nk)
    -- if SizeOfTable(rd) > 0 then
    --     iconImg = rd.pic
    --     local cfg = heroListCfg[rd.key]
    --     if cfg and cfg.quality then
    --         himg = "ac_dlsjl_jl_bg"..cfg.quality..".png"
    --     end
    -- end
    -- local hbg = G_addSp(self.heroEffectLayer,ccp(G_SW / 2,G_SH - 588 - 13),himg,{scale = 1.05,anchorCcp = ccp(0.5,0.5)})
    -- local heroIcon = G_addSp(hbg,getCenterPoint(hbg),iconImg,{anchorCcp=ccp(0.5,0.5)})
    -- if true then
    --     return 
    -- end

    self.isEffEct = true

    local lxgl = G_addOneEff(self.heroEffectLayer,ccp(G_SW / 2,G_SH - 588),40,"ac_dlsjl_eff_lxxg_",{scale = 2,isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    
    G_DelayTime(self.heroEffectLayer,function()
        local lxgl = G_addOneEff(self.heroEffectLayer,ccp(G_SW / 2,G_SH - 588),10,"ac_dlsjl_eff_yhg_",{scale = 2,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        lxgl:setOpacity(0)
        local fadeIn = CCFadeTo:create(0.5, 255)  -- 0.5秒渐现
        local keep = CCDelayTime:create(3.5)       -- 保持2秒
        local fadeOut = CCFadeTo:create(0.5, 0)  -- 0.5秒渐隐
        local callBack = CCCallFunc:create(function()      -- 动画完成后移除

        end)
        local seq = G_getActionSequence({fadeIn,keep,fadeOut,callBack})
        lxgl:runAction(seq)
    end,2)

    G_DelayTime(self.heroEffectLayer,function()
        local himg = "ac_dlsjl_jl_bg6.png"
        local iconImg = "hero_icon_8.png"
        if SizeOfTable(reward) > 0 then
            local rd = FormatItem(reward,nil,true)[1]
            iconImg = rd.pic
            local cfg = heroListCfg[rd.key]
            if cfg and cfg.quality then
                himg = "ac_dlsjl_jl_bg"..cfg.quality..".png"
            end
        end
        local hbg = G_addSp(self.heroEffectLayer,ccp(G_SW / 2,G_SH - 588 - 13),himg,{scale = 1.05,anchorCcp = ccp(0.5,0.5)})
        local heroIcon = G_addSp(hbg,getCenterPoint(hbg),iconImg,{anchorCcp=ccp(0.5,0.5)})
        local scale1 = CCScaleTo:create(0.3, 1)      -- 0-0.3秒从0到1
        local scale2 = CCScaleTo:create(0.5, 0.85)   -- 0.3-0.8
        local callBack = CCCallFunc:create(function()      -- 动画完成后移除
            self.isEffEct = false
            if SizeOfTable(reward) > 0 then
                FormatItem2(reward,true,true)
            end
        end)
        local seq = G_getActionSequence({scale1,scale2,callBack})
        hbg:runAction(seq)
        local xztx = G_addOneEff(self.heroEffectLayer,ccp(G_SW / 2,G_SH - 588),10,"ac_dlsjl_eff_xd_",{isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})

        for k, v in pairs(self.heroIconArr) do
            if v then
                v:runAction(CCFadeOut:create(0.8)) -- 6.0-6.8秒渐隐
            end
        end
    end,6)

    local bcfg = acDlsjlVoApi:getBigRewardCfgByIndex(1)
    local sbReward = FormatItem(self.vo.acCfg[bcfg.p],nil,true)
    local movePoints1 = {
        {x=353, y=610},  -- 0.0~0.1秒
        {x=380, y=630},  -- 0.1~0.2秒
        {x=384, y=665},  -- 0.2~0.3秒
        {x=370, y=697},  -- 0.3~0.4秒
        {x=340, y=714},  -- 0.4~0.5秒
        {x=305, y=715},  -- 0.5~0.6秒
        {x=272, y=703},  -- 0.6~0.7秒
        {x=245, y=680},  -- 0.7~0.8秒
        {x=223, y=611},  -- 0.8~0.9秒
        {x=245, y=542},  -- 0.9~1.0秒
        -- 添加后续坐标点 ▼
        {x=307, y=504},  -- 1.0~1.1秒
        {x=380, y=499},  -- 1.1~1.2秒
        {x=440, y=518},  -- 1.2~1.3秒
        {x=484, y=563},  -- 1.3~1.4秒
        {x=507, y=622},  -- 1.4~1.5秒
        {x=510, y=685},  -- 1.5~1.6秒
        {x=483, y=740},  -- 1.6~1.7秒
        {x=437, y=782},  -- 1.7~1.8秒
        {x=382, y=809},  -- 1.8~1.9秒
        {x=320, y=820}   -- 1.9~2.0秒
        -- 添加后续坐标点 ▲
    }
    local movePoints2 = {
        {x=320, y=820},  -- 0.0秒
        {x=265, y=810},  -- 0.1秒
        {x=215, y=787},  -- 0.2秒
        {x=170, y=754},  -- 0.3秒
        {x=135, y=710},  -- 0.4秒
        {x=114, y=660},  -- 0.5秒
        {x=106, y=605},  -- 0.6秒
        {x=111, y=551},  -- 0.7秒
        {x=130, y=500},  -- 0.8秒
        {x=165, y=455},  -- 0.9秒
        {x=211, y=419},  -- 1.0秒
        {x=263, y=394},  -- 1.1秒
        {x=320, y=385},  -- 1.2秒
        {x=377, y=392},  -- 1.3秒
        {x=430, y=415},  -- 1.4秒
        {x=475, y=453},  -- 1.5秒
        {x=510, y=500},  -- 1.6秒
        {x=529, y=551},  -- 1.7秒
        {x=534, y=623},  -- 1.8秒
        {x=527, y=668},  -- 1.9秒
        {x=510, y=710},  -- 2.0秒
        {x=475, y=755},  -- 2.1秒
        {x=430, y=790},  -- 2.2秒
        {x=377, y=812},  -- 2.3秒
        {x=320, y=820}   -- 2.4秒（用于循环衔接）
    }
    for k, v in pairs(sbReward) do
        local hicon = G_addSp(self.heroEffectLayer,ccp(G_SW/2,G_SH-620),v.pic,{opacity = 0,childNum = 2,scale=0.1,anchorCcp=ccp(0.5,0.5)})
        
        -- 第一阶段动作（带缩放）
        local phase1Move = CCArray:create()
        for i=1,#movePoints1 do
            phase1Move:addObject(CCMoveTo:create(0.1, ccp(movePoints1[i].x, G_SH - movePoints1[i].y)))
        end
        local phase1Scale = CCScaleTo:create(2.0, 0.5) -- 第一阶段缩放
        local phase1Actions = CCSpawn:createWithTwoActions(CCSequence:create(phase1Move), phase1Scale)
        
        -- 第二阶段动作（纯移动，循环两次）
        local phase2Move = CCArray:create()
        for i=1,#movePoints2 do
            phase2Move:addObject(CCMoveTo:create(0.1, ccp(movePoints2[i].x, G_SH - movePoints2[i].y)))
        end
        local phase2Actions = CCRepeat:create(CCSequence:create(phase2Move), 2) -- 循环两次
        
        -- 新增淡出动画
        local callBack = CCCallFunc:create(function()      -- 动画完成后移除
            hicon:setOpacity(255)
        end)
        -- 组合所有动作
        local delay = CCDelayTime:create((k-1)*0.2) -- 初始延迟
        local seq = G_getActionSequence({
            delay,
            callBack,
            phase1Actions,  -- 先执行第一阶段
            phase2Actions,   -- 完成后执行第二阶段
        })
        
        hicon:runAction(seq)
        self.heroIconArr[k] = hicon
    end
end

--点击关闭特效层
function acDlsjlDialog:clickMaskFunc()
    if self.isEffEct then
        return 
    end
    if self.heroEffectLayer then
        self.heroEffectLayer:removeAllChildrenWithCleanup(true)
        self.heroEffectLayer = nil
    end
    self.isEffEct =false
end


function acDlsjlDialog:tick()
    if self and self.cdLb then
        self.cdLb:setString(getlocal("signTotal_cd",{acDlsjlVoApi:getLastTime()}))
    end
end

function acDlsjlDialog:dispose()
    self.heroIconArr = {}
    self.boxNodeArr = {}
    G_rp("public/acDlsjl/acDlsjl")   
    G_rp("public/acDlsjl/acDlsjlEffect") 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
