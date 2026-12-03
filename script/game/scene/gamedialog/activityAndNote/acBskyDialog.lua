-- 活动 博士科研
acBskyDialog=commonDialog:new()

function acBskyDialog:new()
    local nc={}

    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acBskyDialog:dispose()
    G_rp("public/acBsky/acBsky")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acBskyDialog:initTableView()
    G_ap("public/acBsky/acBsky")
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    G_addSp_noPlist(self.bgLayer, "public/acBsky/ac_bsky_bkg.jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0, 1), childNum=0})

    local function sendRequestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            acBskyVoApi:updateData(sData.data.bsky)
            self:initTop()
            self:initContent()
            G_setCache("acBskyCount", tostring(#acBskyVoApi:getAcVo().property))
        end
    end
    socketHelper:bsky_refresh(sendRequestCallBack)
end

function acBskyDialog:initContent()
    if self.panel then
        self.panel:stopAllActions()
        self.panel:removeFromParentAndCleanup(true)
        self.panel=nil
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0,0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

    self.acVo=acBskyVoApi:getAcVo()
    
    self:initMid()
    self:initBottom()
    self:initEff()

    local t1=acBskyVoApi:getAcVo().lock.type1
    local t2=acBskyVoApi:getAcVo().lock.type2
    self:resetPos(t1 or 1, t2 or 1, 1)
end

function acBskyDialog:initEff()
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(self.panel, ccp(135,G_SH-725), self.layerNum, CCSizeMake(380,230), callFun, callFun2, 230, 1)
end

function acBskyDialog:tvHandler(cell,idx,cellH)
    local cfg=acBskyVoApi:getAcCfg()
    self.type3_cfgTb={}
    self.spTb={{},{},{}}
    for k,v in pairs(cfg.type1) do
        local sp=G_addSp(cell, ccp(10, (k-1)*120), "ac_bsky_ship"..v..".png", {anchorCcp=ccp(0,0.5), tag=1000+k})
        -- G_addLb(sp,ccp(50,50),k,36,{anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
        table.insert(self.spTb[1], sp)
    end

    for k,v in pairs(cfg.type2) do
        local sp=G_addSp(cell, ccp(135, (k-1)*120), "newAttIcon_"..v..".png", {anchorCcp=ccp(0,0.5), tag=2000+k})
        -- G_addLb(sp,ccp(50,50),k,36,{anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
        table.insert(self.spTb[2], sp)
    end

    for k,v in pairs(cfg.type3) do
        local type=cfg.showType3[k]
        local numStr=tostring(type==2 and v or v*100)
        self.type3_cfgTb[k]=tostring(v)
        local nbkg=G_addSp(cell, ccp(260, (k-1)*120), "ac_bsky_ship1.png", {anchorCcp=ccp(0,0.5), opacity=0, tag=3000+k})
        -- G_addLb(nbkg,ccp(50,50),k,36,{anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
        local nw=25
        local sx=(100-(#numStr*nw))*0.5+nw*0.5
        local sy=50
        for i=1,#numStr do

            local str=string.sub(numStr, i, i)
            if str=="." then
                local sp=G_addSp(nbkg, ccp(sx-8, sy-10), "ac_bsky_dot.png", {anchorCcp=ccp(0.5,0.5), scale=0.4})
                sx=sx+8
            else
                local sp=G_addSp(nbkg, ccp(sx, sy), "ac_bsky_num"..str..".png", {anchorCcp=ccp(0.5,0.5), scale=0.5})
                sx=sx+25
            end
        end
        if type==1 then
            local sp=G_addSp(nbkg, ccp(sx, sy), "ac_bsky_bai.png", {anchorCcp=ccp(0.5,0.5), scale=0.8})
        end
        table.insert(self.spTb[3], nbkg)
    end

end

function acBskyDialog:startEff(reward)
    local function overFun()
        self.maskSp:removeFromParentAndCleanup(true)
        self.maskSp=nil
        self:endEff(reward)
    end
    self.maskSp=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=10, callFun=overFun, opacity=0} )
    self.reward=reward
    self.topHtb={#self.spTb[1]*120, #self.spTb[2]*120, #self.spTb[3]*120}
    self.maxSpeed=100
    self.flyIdx=0
    self.addSpeed=1
    self.endIdxTb={reward[1][4], reward[1][5]}
    for k,v in pairs(self.type3_cfgTb) do
        if v==tostring(reward[1][2]) then
            self.endIdxTb[3]=k
        end
    end
    self.lightEff=G_addOneEff(self.bgLayer, ccp(320, G_SH-595), 15, "ac_bsky_eff", {delay = 0.08, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    -- local function callFun()
        -- self:endEff(reward)
    -- end
    -- E_dealyFun(self.lightEff, 2, callFun)
end

function acBskyDialog:fastTick(dt)
    if self.flyIdx==nil then
        do return end
    end
    self.flyIdx=self.flyIdx+1

    if self.flyIdx<=30 then
        self.addSpeed=self.addSpeed+1
    elseif self.flyIdx>30 then
        self.addSpeed=math.max(self.addSpeed-1, 10)
    end

    local ty=0
    local speed1=self.addSpeed
    local speed2=self.addSpeed
    local speed3=self.addSpeed*2
    if self.flyIdx>50 then
        local targetY=G_getPy(self.spTb[1][self.endIdxTb[1]])
        if targetY==120 then
            speed1=0
        elseif targetY<220 and targetY>120 then
            speed1=math.ceil((targetY-120)/10)
        end

        local targetY=G_getPy(self.spTb[2][self.endIdxTb[2]])
        if speed1==0 then
            if targetY==120 then
                speed2=0
            elseif targetY<220 and targetY>120 then
                speed2=math.ceil((targetY-120)/10)
            end
        end

        local targetY=G_getPy(self.spTb[3][self.endIdxTb[3]])
        if speed2==0 then
            if targetY==120 then
                speed3=0
            elseif targetY<220 and targetY>120 then
                speed3=math.ceil((targetY-120)/10)
            end
        end
    end

    local t1=acBskyVoApi:getAcVo().lock.type1 or 0
    local t2=acBskyVoApi:getAcVo().lock.type2 or 0
    if speed1>0 and t1==0 then
        for k,v in pairs(self.spTb[1]) do
            ty=G_getPy(v)-speed1
            G_setPy(v, ty)
            if ty<-120 then
                G_setPy(v, ty+self.topHtb[1])
            end
        end
    end

    if speed2>0 and t2==0 then
        for k,v in pairs(self.spTb[2]) do
            ty=G_getPy(v)-speed2
            G_setPy(v, ty)
            if ty<-120 then
                G_setPy(v, ty+self.topHtb[2])
            end
        end
    end

    if speed3>0 then
        for k,v in pairs(self.spTb[3]) do
            ty=G_getPy(v)-speed3
            G_setPy(v, ty)
            if ty<-120 then
                G_setPy(v, ty+self.topHtb[3])
            end
        end
    end

    if speed1==0 and speed2==0 and speed3==0 then
        self:endEff(self.reward)
    end
end

function acBskyDialog:resetPos(idx1, idx2, idx3)
    idx1=idx1 or self.endIdxTb[1] or 1
    idx2=idx2 or self.endIdxTb[2] or 1
    idx3=idx3 or self.endIdxTb[3] or 1

    for k,v in pairs(self.spTb[1]) do
        local sy=(k-idx1)*120+120
        G_setPy(v, sy)
    end

    for k,v in pairs(self.spTb[2]) do
        local sy=(k-idx2)*120+120
        G_setPy(v, sy)
    end

    for k,v in pairs(self.spTb[3]) do
        local sy=(k-idx3)*120+120
        G_setPy(v, sy)
    end

    if idx1==1 then
        G_setPy(self.spTb[1][#self.spTb[1]], 0)
    elseif idx1==#self.spTb[1] then
        G_setPy(self.spTb[1][1], 240)
    end

    if idx2==1 then
        G_setPy(self.spTb[2][#self.spTb[2]], 0)
    elseif idx2==#self.spTb[2] then
        G_setPy(self.spTb[2][1], 240)
    end

    if idx3==1 then
        G_setPy(self.spTb[3][#self.spTb[3]], 0)
    elseif idx3==#self.spTb[3] then
        G_setPy(self.spTb[3][1], 240)
    end
end

function acBskyDialog:endEff(reward)
    self:resetPos()
    self.flyIdx=nil
    local function removeEff()
        if self.lightEff then
            self.lightEff:stopAllActions()
            self.lightEff:removeFromParentAndCleanup(true)
            self.lightEff=nil
            self:showReward(reward)
        end
    end
    if self.lightEff then
        E_fadeOut(self.lightEff, 0.5)
        E_fadeIn(self.lightEff, 0.2, nil, 0.5)
        E_fadeOut(self.lightEff, 0.2, nil, 0.7)
        E_fadeIn(self.lightEff, 0.1, nil, 0.9)
        E_fadeOut(self.lightEff, 0.5, removeEff,1)
    end
end

function acBskyDialog:initTop()
    -- info
    local vo=acBskyVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-120),timeStr,28,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={{},{acBskyVoApi:getAcCfg().drawLimit}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 7, "ac_bsky_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    -- desc
    local sy=G_SH-262
    G_addWrapLb(self.bgLayer,ccp(180, sy),getlocal("activity_bsky_title"),G_getLS(32,25),280,{anchorCcp=ccp(0,0.5), lbType="center"})
    sy=sy-72
    G_addWrapLb(self.bgLayer,ccp(210, sy),getlocal("ac_bsky_smallTitle"),G_getLS(22,18),230,{anchorCcp=ccp(0,0.5), lbType="center"})
    sy=sy-48
    G_addWrapLb(self.bgLayer,ccp(110, sy),getlocal("ac_bsky_smallDesc1"),G_getLS(20,16),420,{anchorCcp=ccp(0,0.5)})
    sy=sy-36
    G_addWrapLb(self.bgLayer,ccp(110, sy),getlocal("ac_bsky_smallDesc2",{acBskyVoApi:getAcCfg().inheritCost}),G_getLS(20,16),420,{anchorCcp=ccp(0,0.5)})

    -- lb
    sy=sy-50
    local lbW=100
    G_addWrapLb(self.bgLayer,ccp(150, sy),getlocal("ac_bsky_st1"),G_getLS(20,14),lbW,{anchorCcp=ccp(0,0.5), lbType="center"})
    G_addWrapLb(self.bgLayer,ccp(170+lbW+3, sy),getlocal("ac_bsky_st2"),G_getLS(20,14),lbW,{anchorCcp=ccp(0,0.5), lbType="center"})
    G_addWrapLb(self.bgLayer,ccp(190+(lbW+3)*2, sy),getlocal("ac_bsky_st3"),G_getLS(20,14),lbW,{anchorCcp=ccp(0,0.5), lbType="center"})

    -- btn
    local function selectFun()
        acBskyVoApi:showCCDialog(self.layerNum+1)
    end
    G_addSp(self.bgLayer, ccp(G_SW-66, G_SH-360), "ac_common_img2.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=selectFun})

   

    -- local function showReward()
    --     local rdTb=FormatItem(acBskyVoApi:getAcCfg().pool, true, true)
    --     G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {getlocal("ac_bsky_get_btn_rd_title")}, {rdTb}, getlocal("ac_jjhd_award"),nil,nil,true)
    -- end
    -- G_addSp(self.bgLayer, ccp(80, G_SH-360), "newUI_box.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showReward, scale=1.5})
end

function acBskyDialog:initMid()
    local vo=acBskyVoApi:getAcVo()
    local function drawFun()
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                FormatItem2(sData.data.bsky.reward, true, true)
                self:initContent()
            end
        end
        socketHelper:bsky_getfree(sendRequestCallBack)
    end
    if vo.ifreward==false then
        local boxSp=G_addSp(self.panel, ccp(G_SW-66, G_SH-440), "ac_bsky_box.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=drawFun})
        local time = 0.1
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)
        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        boxSp:runAction(repeatForever)
    else
        G_addSp(self.panel, ccp(G_SW-66, G_SH-440), "ac_bsky_box2.png", {anchorCcp=ccp(0.5,0.5)})
    end

    local function refreshFun()
        self:initContent()
    end
    local function lockFun(a,b,tag)
        local td = acBskyLockDialog:new()
        local dataTb={idx=tag, refreshFun=refreshFun}
        local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, dataTb=dataTb}
        td:init(params)
    end
    local sy=G_SH-770
    local btn=G_addSp(self.panel, ccp(200,sy), "ac_bsky_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=lockFun, tag=1})
    local lw=G_getW(btn)-50
    local ly=G_getH(btn)*0.5
    local pidx=(acBskyVoApi:getAcVo().lock.type1 or 0)>0 and 1 or 2
    G_addSp(btn, ccp(lw+5, ly), "ac_bsky_lock"..pidx..".png", {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(btn, ccp(0, ly), getlocal("ac_bsky_st1"), G_getLS(20,14), lw, {anchorCcp=ccp(0,0.5), lbType="center"})

    if pidx==1 then
        local s2=acBskyVoApi:getAcVo().lock.type2 or 0
        local ss2=acBskyVoApi:getAcCfg().type2[s2]
        local btn=G_addSp(self.panel, ccp(320,sy), "ac_bsky_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=lockFun, tag=2})
        local pidx=s2>0 and 1 or 2
        G_addSp(btn, ccp(lw+5, ly), "ac_bsky_lock"..(s2>0 and 1 or 2)..".png", {anchorCcp=ccp(0,0.5)})
        local str= s2>0 and "property_"..ss2 or "ac_bsky_st2"
        G_addWrapLb(btn, ccp(0, ly), getlocal(str), G_getLS(20,14), lw, {anchorCcp=ccp(0,0.5), lbType="center"})
    end
end

function acBskyDialog:showReward(rdList)
    local td = acBskyRewardDialog:new()
    local dataTb={rdList=rdList}
    local params = {width = G_SW, height = G_SH, layerNum = self.layerNum+1, parent = self, dataTb=dataTb}
    td:init(params)
end

function acBskyDialog:initBottom()

    local vo=acBskyVoApi:getAcVo()
    local costNum=vo.acCfg.costPropNums[1]
    if vo.lock.type1 and vo.lock.type2 then
        costNum=vo.acCfg.costPropNums[3]
    elseif vo.lock.type1 or vo.lock.type2 then
        costNum=vo.acCfg.costPropNums[2]
    end
    local hasNum=bagVoApi:getItemNumId(6766)

    local function getFun1()
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                self:startEff(sData.data.bsky.reward)
                bagVoApi:useItemNumId(6766,costNum)
                self:initContent()
            end
        end
        if hasNum>=costNum then
            socketHelper:bsky_lottery(1, sendRequestCallBack)
        else
            local function callFun()
                G_closeAllCommonDialog()
                mainUiQuickBtn:showDailyHappy("tjlb")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_get_goto_buy", {costNum, hasNum, costNum-hasNum}),nil,self.layerNum+30,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end

    local function getFun2()
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                self:showReward(sData.data.bsky.reward)
                bagVoApi:useItemNumId(6766,costNum*10)
                self:initContent()
            end
        end
        if hasNum>=costNum*10 then
            socketHelper:bsky_lottery(10, sendRequestCallBack)
        else
            local function callFun()
                G_closeAllCommonDialog()
                mainUiQuickBtn:showDailyHappy("tjlb")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_get_goto_buy", {costNum*10, hasNum, costNum*10-hasNum}),nil,self.layerNum+30,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end

    local sy=G_SH-850
    local btn=G_addBtn(self.panel, self.layerNum, ccp(G_SW*0.33,sy-38), nil, "newUI_btn7.png", "newUI_btn7.png", getFun1, {anchorCcp=ccp(0.5,0.5), scale=0.75})
    G_addLb(btn, G_getC(btn), getlocal("ac_bsky_btn", {1}), G_getLS(25,22), {anchorCcp=ccp(0.5,0.5)})
    local lx=G_getW(btn)*0.5-10
    local ly=G_getH(btn)+15
    G_addSp(btn, ccp(lx, ly), "ac_bsky_icon1.png", {anchorCcp=ccp(1,0.5), scale=0.8})
    G_addLb(btn, ccp(lx+2, ly), costNum, 25, {anchorCcp=ccp(0,0.5), fColor=(hasNum<costNum and G_ColorRed)})
    btn:setEnabled(vo.lastNum>0)

    local btn=G_addBtn(self.panel, self.layerNum, ccp(G_SW*0.7,sy-38), nil, "newUI_btn8.png", "newUI_btn8.png", getFun2, {anchorCcp=ccp(0.5,0.5), scale=0.75})
    G_addLb(btn, G_getC(btn), getlocal("ac_bsky_btn", {10}), G_getLS(25,22), {anchorCcp=ccp(0.5,0.5)})
    G_addSp(btn, ccp(lx, ly), "ac_bsky_icon1.png", {anchorCcp=ccp(1,0.5), scale=0.8})
    G_addLb(btn, ccp(lx+2, ly), costNum*10, 25, {anchorCcp=ccp(0,0.5), fColor=(hasNum<costNum*10 and G_ColorRed)})
    btn:setEnabled(vo.lastNum>=10)

    G_addLb(self.panel, ccp(G_SW*0.5, G_SH-G_is5x(1028, 930)), getlocal("arena_numLeft", {vo.lastNum}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
end

function acBskyDialog:update()
    
end

function acBskyDialog:tick()
    local vo=acBskyVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end


-- 选择锁定界面
acBskyLockDialog=newSmallDialog:new()

function acBskyLockDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acBskyLockDialog:initContent()
    local idx=self.dataTb.idx
    self.selTb={}
    local showTb=acBskyVoApi:getAcCfg("type"..idx)
    local lbStrTb={}
    self.curSix=acBskyVoApi:getAcVo().lock["type"..idx] or 0
    self.oldIdx=self.curSix

    self.bgLayer:setVisible(false)
    local function closeFun()
        local function sendRequestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acBskyVoApi:updateData(sData.data.bsky)
                if self.dataTb.refreshFun then
                    self.dataTb.refreshFun()
                end
                self:close()
            end
        end
        local lockParm={}
        local sid=self.curSix==0 and self.oldIdx or self.curSix
        lockParm.type1=idx==1 and sid or nil
        lockParm.type2=idx==2 and sid or nil
        if self.curSix==self.oldIdx then
            self:close()
        elseif self.oldIdx~=0 and self.curSix==0 then
            local function callFun()
                if lockParm.type1 then
                    local s2=acBskyVoApi:getAcVo().lock.type2 or 0
                    socketHelper:bsky_cancelLock({"type1", s2>0 and "type2" or nil}, sendRequestCallBack)
                else
                    socketHelper:bsky_cancelLock({"type2"}, sendRequestCallBack)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_lock_tips3", {lbStrTb[self.oldIdx]}),nil,self.layerNum+30,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        elseif self.oldIdx==0 then
            local function callFun()
                socketHelper:bsky_lock(lockParm, sendRequestCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_lock_tips1", {lbStrTb[self.curSix]}),nil,self.layerNum+30,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        else
            local function callFun()
                socketHelper:bsky_lock(lockParm, sendRequestCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_bsky_lock_tips2", {lbStrTb[self.oldIdx], lbStrTb[self.curSix]}),nil,self.layerNum+30,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end

    G_addScale9Sp(self.dialogLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=10, callFun=closeFun} )

    local bkgSp=G_addScale9Sp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "TankInforPanel.png", CCRect(168, 86, 10, 10), CCSizeMake(580, 400), {anchorCcp=ccp(0.5,0.5), childNum=100, layerNum=self.layerNum+1, touchNum=20, callFun=function()end} )
    local bw=G_getW(bkgSp)
    local bh=G_getH(bkgSp)
    local titleSp=G_addSp(bkgSp, ccp(bw*0.5, bh-35), "ac_bsky_img3.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleSp,G_getC(titleSp),getlocal("ac_bsky_lock", {getlocal("ac_bsky_st"..idx)}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    for k,v in pairs(showTb) do
        local str=""
        if idx==1 then
            str=getlocal("armyUniform_suit_"..v)
        else
            str=getlocal("property_"..v)
        end
        table.insert(lbStrTb, str)
    end

    local function selectFun(a,b,tag)
        for k,v in pairs(self.selTb) do
            self.selTb[k]:setOpacity(0)
        end
        if self.curSix~=tag then
            self.curSix=tag
            self.selTb[tag]:setOpacity(255)
        else
            self.curSix=0
        end
    end
    for k,v in pairs(lbStrTb) do
        local ix=3
        local xTb={400, 50, 225}
        local sx=xTb[(k%3)+1]
        local sy=bh-90-(math.ceil(k/ix)-1)*80
        G_addSp(bkgSp, ccp(sx, sy), "newUI_select2.png", {anchorCcp=ccp(0.5,0.5)})
        self.selTb[k]=G_addSp(bkgSp, ccp(sx, sy), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, callFun=selectFun, touchNum=30, tag=k})
        if k~=self.curSix then
            self.selTb[k]:setOpacity(0)
        end
        G_addWrapLb(bkgSp,ccp(sx+30, sy),v,G_getLS(22,16),120,{anchorCcp=ccp(0,0.5)})
    end
end


acBskyRewardDialog=newSmallDialog:new()

function acBskyRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acBskyRewardDialog:initContent()
    self.bgLayer:setVisible(false)
    -- local bkgSp=G_addScale9Sp(self.dialogLayer, ccp(0,0), "TankInforPanel.png", CCRect(168, 86, 10, 10), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=20, callFun=function()end} )
    local bkg=G_addSp_noPlist(self.dialogLayer, "public/acBsky/ac_bsky_bkg2.jpg", ccp(0, G_SH), {anchorCcp=ccp(0, 1), childNum=10})
    local bkgSp=G_addSp(bkg, ccp(G_SW*0.5, G_getH(bkg)-300), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5,1)})
    local bw=G_getW(bkgSp)
    local bh=G_getH(bkgSp)

    local sx=G_SW*0.5
    local sy=bh-20
    G_addOneEff(bkgSp, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(bkgSp, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(36,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10})

    local rdList=self.dataTb.rdList
    if #rdList>1 then
        sy=sy-50
    else
        sy=sy-100
    end
    for k,v in pairs(rdList) do
        local randAttNameStr, randAttValueStr = armyUniformVoApi:getRandAttUp(v[1], v[2], true)
        G_addLb(bkgSp, ccp(sx,sy), randAttNameStr..randAttValueStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorEquipOrange})
        sy=sy-28
    end
    
    local function ccFun()
        self:close()
        acBskyVoApi:showCCDialog(self.layerNum+1)
    end
    sy=-80
    local btn=G_addBtn(bkgSp, self.layerNum+20, ccp(G_SW*0.25,sy), getlocal("ac_bsky_get_btn_cc"), "ac_bsky_btn1.png", "ac_bsky_btn1.png", ccFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    tolua.cast(btn:getChildByTag(11),"CCLabelTTF"):setColor(ccc3(38,29,27))

    local function xlFun()
        self:close()
    end
    local btn=G_addBtn(bkgSp, self.layerNum+20, ccp(G_SW*0.75,sy), getlocal("ac_bsky_get_btn_xl"), "ac_bsky_btn2.png", "ac_bsky_btn2.png", xlFun, {anchorCcp=ccp(0.5,0.5), lbTag=12})
    tolua.cast(btn:getChildByTag(12),"CCLabelTTF"):setColor(ccc3(38,29,27))
end



