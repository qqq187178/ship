acLpbxDialog=commonDialog:new()

function acLpbxDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.spTb1={}
    self.spTb2={}
    self.spTb3={}
    self.reward = {}
    self.answerArr = {}
    self.lineTb = {}
    self.state = 0 -- 0 正常 1 点击抽取 2 后台返回结果 3 动画播放结束
    self.maxRow = 5
    self.offsetY = 15
    self.moveDisNum=200
    self.itemHeight = 100
    self.itemSpacing = 20
    self.selectMul = false              --翻倍收益
    self.effectType = false             --特效标志 因为特效在接口返回之后播放 接口返回之后数据变了 类型也变了 所以要提前记录
    G_ap("public/acLpbx/acLpbx")
    G_ap("public/acQcbs/acQcbs")       --抽奖记录图标
    G_ap("public/acFtyx/acFtyx1")
	return nc
end	

function acLpbxDialog:initBg()

    local function touchDialog()
        if self.state == 2 then
          self.state = 3
          -- 暂停动画
          -- self:close()
        end
    end
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect)
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    self.touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.touchDialogBg,1)

    local vo=acLpbxVoApi:getAcVo()
    if not G_isToday(vo.lastTime) then
        acLpbxVoApi:refreshClear()
    end

    local rewardLayer = CCLayer:create()
    rewardLayer:setPosition(ccp(0,0))
    self.bgLayer:addChild(rewardLayer,5)
    self.rewardLayer = rewardLayer

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo= acLpbxVoApi:getAcVo()
    --结果固定在第三排
    self.selectPositionY = self.offsetY + (3-1) * (self.itemHeight + self.itemSpacing)

    self.bkg1 = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_bg1.jpg", ccp(0,G_SH - 78), {anchorCcp=ccp(0,1)})
    self.bkg2 = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_bg2.jpg", ccp(0,G_SH - 78), {anchorCcp=ccp(0,1)})

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local str= getlocal("activity_timeLabel") .. ":" .. timeStr
    local timeLabel=GetTTFLabel(str,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 96))
    self.bgLayer:addChild(timeLabel)
    self.timeLabel = timeLabel

    self.lpTitle1 = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - 177),getlocal("ac_lpbx_lp_title1_v" ..self.vo.appear),G_getLS(34,30),440,{fColor = ccc3(32,43,60),lbTypeV = "center",lbType = "center",anchorCcp = ccp(0.5,0.5)})
    self.lpTitle2 = G_addWrapLb(self.bgLayer,ccp(G_getPx(self.lpTitle1) - 1,G_getPy(self.lpTitle1)+1),getlocal("ac_lpbx_lp_title1_v" ..self.vo.appear),G_getLS(34,30),440,{lbTypeV = "center",lbType = "center",anchorCcp = ccp(0.5,0.5)})

    local tb = {anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 10, G_SH-105), 6, "ac_lpbx_info_v" .. self.vo.appear .. "_des",tb)

     -- 开始转盘按钮
     local function rewardTiantang()
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime()
		end
        local gemNum = self.selectMul and self.vo.acCfg.mulCost or self.vo.acCfg.cost
        
        local params = {}
        if self.vo.f ~= 1 and not acLpbxVoApi:isSeniorLb() then
            params.free = 1
            gemNum = 0
        end

        if self.selectMul then
            params.mul = self.vo.acCfg.mul
        end

        if acLpbxVoApi:isSeniorLb() then --高级版固定一次或多次免费
            params = {}
            gemNum = 0
        end

        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data.lpbx then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acLpbxVoApi:updateData(sData.data.lpbx)
                        self:checkAnswer(sData.data.lpbx.pic)
                        -- self:updateUI()
                        if sData.data.lpbx.reward then
                            self.reward = sData.data.lpbx.reward
                        end
                        self:startPalyAnimation()
                        self.isChangeDataNew = acLpbxVoApi:isSeniorLb()
                        
                        playerVoApi:setGems(playerVoApi:getGems() - gemNum)
                    end
                end
            else
                --错误码
            end
        end
        socketHelper:lpbx_lottery(params,callback)
	end
	local rechargeItem=GetButtonItem("ac_lpbx_cjan.png","ac_lpbx_cjan.png","ac_lpbx_cjan.png",rewardTiantang,nil,"",24)
	local rechargeBtn=CCMenu:createWithItem(rechargeItem);
    rechargeItem:setAnchorPoint(ccp(0.5,0))
	rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	rechargeBtn:setPosition(ccp(G_VisibleSizeWidth/2,G_SH - 896))
	self.bgLayer:addChild(rechargeBtn,2)
    self.rechargeBtn = rechargeBtn
    self.rechargeItem = rechargeItem

    self.rechargeItem:setSelectedImage(nil)
    --按钮特效
    local boxEffect = G_addOneEff(rechargeItem, ccp(G_getW(rechargeItem) / 2,G_getH(rechargeItem) / 2 + 7), 10, "ac_lpbx_btn_eff_", {delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.boxEffect = boxEffect
    local lplb1 = G_addWrapLb(rechargeItem,ccp(G_getW(rechargeItem) / 2,G_getH(rechargeItem) / 2 + 11),getlocal("ac_lpbx_lp_btn_v" ..self.vo.appear),G_getLS(24,20),200,{fColor = ccc3(254,249,183),lbTypeV = "center",lbType = "center",anchorCcp = ccp(0.5,0.5)})
    local lplb2 = G_addWrapLb(rechargeItem,ccp(G_getPx(lplb1) - 1,G_getPy(lplb1)+1),getlocal("ac_lpbx_lp_btn_v" ..self.vo.appear),G_getLS(24,20),200,{fColor = ccc3(156,77,40),lbTypeV = "center",lbType = "center",anchorCcp = ccp(0.5,0.5)})
    self.lplb1 = lplb1
    self.lplb2 = lplb2

     -- 排名奖励预览
    local function showRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLpbxRewardSD"
        local td = acLpbxRewardSD:new()
        local initData = {
            layerNum = self.layerNum + 10,
            titleStr = getlocal("ac_ryml_tab1"),
            noTouch = true,
            dataTb = {
                reward = acLpbxVoApi:getPreRewardData()
            }
        }
        td:init(initData)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, 175), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
    
    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        local params = {
                            layerNum = self.layerNum + 2,
                            log = sData.data.log
                        }
                        acLpbxVoApi:showRecordSD(params)
                    end
                end
            end
        end
        socketHelper:lpbx_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bgLayer,self.layerNum, ccp(0, 175),"","ac_qcbs_log.png","ac_qcbs_log.png",recordFunc,{anchorCcp=ccp(0, 0.5), touchNum=7})
    self:initMultipleNode()

    self.isChangeDataOld = acLpbxVoApi:isSeniorLb()
    self.isChangeDataNew = acLpbxVoApi:isSeniorLb()
    self:initTableView()
    self:updateUI()
end

function acLpbxDialog:loadingData()
   
end

function acLpbxDialog:updateUI()
    self:selectMult()

    self.mulFl:setVisible(self.vo.f == 1)
    self.gemFl:setVisible(self.vo.f == 1)
    self.boxEffect:setVisible(self.vo.f == 0)

    local btnImg = self.vo.f == 1 and "ac_lpbx_cjan.png" or "ac_lpbx_cjan1.png"
    local color1 = self.vo.f == 1 and ccc3(254,249,183) or ccc3(224,255,228)
    local color2 = self.vo.f == 1 and ccc3(156,77,40) or ccc3(4,120,69)
    local draw_str = self.vo.f == 1 and getlocal("ac_lpbx_lp_btn_v" ..self.vo.appear) or getlocal("daily_lotto_tip_2")
    
    G_changeBtnNormalImage(self.rechargeItem,btnImg)
    if self.isChangeDataOld ~= self.isChangeDataNew then --是否需要刷新数据
        self.taskData = acLpbxVoApi:getDrawData()
        self.maxRow = SizeOfTable(self.taskData[1])
        self.spTb1={}
        self.spTb2={}
        self.spTb3={}
        if self.tv then
            self.tv:reloadData()
        end
        self.isChangeDataOld = self.isChangeDataNew
        if self.isChangeDataOld then
            G_showTipsDialog(getlocal("ac_lpbx_gjlp_tips"))
        end
    end

    local lbs = acLpbxVoApi:isSeniorLb()

    if lbs then
        color1 = G_ColorGreenNew
        color2 = ccc3(0,75,51)
        draw_str = getlocal("daily_lotto_tip_2")
        self.mulFl:setVisible(false)
        self.gemFl:setVisible(false)
        self.boxEffect:setVisible(true)
        G_changeBtnNormalImage(self.rechargeItem, "ac_lpbx_cjan1.png")
    end

    self.lplb1:setColor(color1)
    self.lplb2:setColor(color2)
    self.lplb1:setString(draw_str)     --G_ColorGreenNew  ccc3(156,77,40)
    self.lplb2:setString(draw_str)
    
    self.light1:setVisible(lbs)
    self.light2:setVisible(lbs)

    self.bkg1:setVisible(not lbs)
    self.bkg2:setVisible(lbs)

    local lp_str = lbs and getlocal("ac_lpbx_lp_title2_v" ..self.vo.appear) or getlocal("ac_lpbx_lp_title1_v" ..self.vo.appear)
    self.lpTitle1:setString(lp_str)
    self.lpTitle2:setString(lp_str)
end

function acLpbxDialog:initMultipleNode()
    local mulFunc = function()
        self:selectMult(true)
    end
    local mulFl = G_addSp(self.bgLayer,ccp(G_SW / 2, G_getPy(self.rechargeBtn)+130),"ac_lpbx_5bcjd.png",{anchorCcp = ccp(0.5,0.5)})
    self.mulSelSp = G_addSp(mulFl,ccp(85,G_getH(mulFl) / 2),"newUI_select1.png",{scale = 0.6,layerNum = self.layerNum + 1,callFun = mulFunc,anchorCcp = ccp(1,0.5)})
    G_addWrapLb(mulFl,ccp(G_getPx(self.mulSelSp) + 2,G_getPy(self.mulSelSp)),getlocal("ac_lpbx_lp_mul",{self.vo.acCfg.mul}),G_getLS(18,16),130,{lbTypeV = "center",lbType = "left",anchorCcp = ccp(0,0.5)})
    self.mulFl = mulFl

    --消耗钻石  "IconGold.png"
    local gemFl = G_addSp(self.bgLayer,ccp(G_SW / 2, G_getPy(self.rechargeBtn)+70),"ac_lpbx_gem_fl.png",{anchorCcp = ccp(0.5,0)})
    local gemSp = G_addSp(gemFl,ccp(G_getW(gemFl) / 2 - 5,G_getH(gemFl) / 2),"IconGold.png",{layerNum = self.layerNum + 1,anchorCcp = ccp(1,0.5)})
    self.gemLb = G_addWrapLb(gemFl,ccp(G_getPx(gemSp) + 2,G_getPy(gemSp)),"X100",G_getLS(18,16),130,{lbTypeV = "center",lbType = "left",anchorCcp = ccp(0,0.5)})
    self.gemFl = gemFl
end

function acLpbxDialog:selectMult(able)
    if able then
        self.selectMul = not self.selectMul
    end
    local str = self.selectMul and "newUI_select1.png" or "newUI_select2.png"
    G_changeSprite(self.mulSelSp,str)
    local price = self.selectMul and self.vo.acCfg.mulCost or self.vo.acCfg.cost
    self.gemLb:setString("X" .. price)
end

function acLpbxDialog:initTableView()
    -- self.tvH = self.maxRow * self.itemHeight + (self.maxRow - 1) * self.itemSpacing 
    self.tvH = 533
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    -- self.taskData = {
    --     {p={{p5751=200,index=1},{p5752=1,index=2},{p5752=1,index=3},{p5752=1,index=4},{p5752=1,index=5},{p5752=1,index=6}}},
    --     {p={{p5751=200,index=1},{p5752=1,index=2},{p5752=1,index=3},{p5752=1,index=4},{p5752=1,index=5},{p5752=1,index=6}}},
    --     {p={{p5751=200,index=1},{p5752=1,index=2},{p5752=1,index=3},{p5752=1,index=4},{p5752=1,index=5},{p5752=1,index=6}}},
    -- }
    self.taskData = acLpbxVoApi:getDrawData()
    self.maxRow = SizeOfTable(self.taskData[1])
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(520,self.tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setPosition(ccp(60,G_SH - 783))
    self.taskLayer:addChild(self.tv)

    --阴影遮罩
    local mask = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_prop_mask.png", ccp(G_SW/ 2,G_SH - 515), {anchorCcp=ccp(0.5,0.5)})
    
    --红色光圈
    local light1 = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_bk_line1.png", ccp(318,G_SH - 525), {anchorCcp=ccp(0.5,0.5)})
    self.light1 = light1
    local light2 = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_bk_line2.png", ccp(318,G_SH - 552), {anchorCcp=ccp(0.5,0.5)})
    self.light2 = light2

    local fl_glow = G_addSp_noPlist(self.bgLayer, "public/acLpbx/ac_lpbx_bk_gl.png", ccp(320,G_SH - 510), {anchorCcp=ccp(0.5,0.5)})
    fl_glow:setVisible(false)
    self.fl_glow = fl_glow
    -- self:showFlGlAni(fl_glow)
    --2个边框效果
    local leftFl = G_addSp(self.bgLayer,ccp(59,G_SH - 733),"ac_lpbx_bkxt.png",{anchorCcp = ccp(0.5,0.5)})
    local rightFl = G_addSp(self.bgLayer,ccp(577,G_SH - 733),"ac_lpbx_bkxt.png",{anchorCcp = ccp(0.5,0.5)})
    leftFl:setVisible(false)
    rightFl:setVisible(false)
    -- self:showFlAni(leftFl,1)
    -- self:showFlAni(rightFl,2)
    self.leftFl = leftFl
    self.rightFl = rightFl

    --蓝色线条
    local mH = 1136
    local playTb={4,5,6,7,8,9,10,9,8,7,6,5,4}
    local line1 = G_addOneEff(self.bgLayer, ccp(83,G_SH - (520)), 10, "ac_lpbx_line_eff_", {delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local line2 = G_addOneEff(self.bgLayer, ccp(555,G_SH - (520)), 10, "ac_lpbx_line_eff_", {delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    line2:setScaleY(-1)
    local line3 = G_addOneEff(self.bgLayer, ccp(393,G_SH - (520)), 10, "ac_lpbx_line_eff_", {playTb=playTb,delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    line1:setVisible(false)
    line2:setVisible(false)
    line3:setVisible(false)
    local line4 = G_addOneEff(self.bgLayer, ccp(410,G_SH - (520)), 10, "ac_lpbx_line_eff_", {playTb=playTb,delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    line4:setScaleY(-1)

    local line5 = G_addOneEff(self.bgLayer, ccp(229,G_SH - (520)), 10, "ac_lpbx_line_eff_", {playTb=playTb,delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local line6 = G_addOneEff(self.bgLayer, ccp(246,G_SH - (520)), 10, "ac_lpbx_line_eff_", {playTb=playTb,delay = 0.1,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    line6:setScaleY(-1)
    line4:setVisible(false)
    line5:setVisible(false)
    line6:setVisible(false)
    self.lineTb = {{line1,line5},{line6,line3},{line4,line2}}
end

function acLpbxDialog:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local size = CCSizeMake(width,self.tvH)
    if fn=="numberOfCellsInTableView" then
        -- if(next(self.taskData)==nil)then
        --     return 0
        -- end
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        if self.taskData then
            local sx = 100
            local mW = 80
            local mid = 80
            local rectPic = acLpbxVoApi:isSeniorLb() and "ac_lpbx_djfg_2.png" or "ac_lpbx_djfg_1.png"
            for k,v in pairs(self.taskData) do
                for _k,_v in pairs(v) do
                  
                    local x = sx + (k - 1) * (mW + mid)
                    local y = self.offsetY + (_k - 1) * (self.itemHeight+ self.itemSpacing)
                    
                    if _k == 3 then
                        G_addSp(cell,ccp(x,y),rectPic,{childNum = -1,anchorCcp = ccp(0.5,0.5)})
                    end
                    
                    local item,scale= G_addItem(cell,self.layerNum,ccp(x,y),mW,_v,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})
                    self["spTb"..k][_k]={}
                    self["spTb"..k][_k].id = _k
                    self["spTb"..k][_k].sp = item
                    self["spTb"..k][_k].pos = ccp(x,y)
                    self["spTb"..k][_k].scale = scale

                    -- if _k == 4 then
                    --     local sc1 = 100 / item:getContentSize().width
                    --     local sc = CCScaleTo:create(0.7,sc1)
                    --     item:runAction(sc)
                    --     G_addOneEff(item, ccp(G_getW(item) / 2,G_getH(item) / 2), 8,"ac_lpbx_dj_eff_", {delayTime1 = 0.7,isOne = true,delay = 0.1,scale=1 / sc1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    -- end
                    -- G_addLb(item,ccp(50,50),_k,30,{fColor = ccc3(255,0,0)})
                end
            end
        end
        -- self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acLpbxDialog:startPalyAnimation()
    self.spTb1Speed=math.random(5,10) 
    self.spTb2Speed=math.random(7,15)
    self.spTb3Speed=math.random(10,20)
    self.moveDis=0
    self.state = 2
    self.isStop1=false
    self.isStop2=false
    self.isStop3=false
    self.touchDialogBg:setIsSallow(true) -- 点击事件透下去
    for i=1,3 do
        local tb = self["spTb"..i]
        for key, value in pairs(tb) do
            value.sp:setScale(value.scale)
        end
        self.lineTb[i][1]:setVisible(true)
        self.lineTb[i][2]:setVisible(true)
    end
    if self.isChangeDataOld then  --高级轮盘特效
        self:showFlAni(self.leftFl,1)
        self:showFlAni(self.rightFl,2)
        self.light1:setVisible(true)
        self.light2:setVisible(true)
    end
end

function acLpbxDialog:stopPlayAnimation()
    self.state = 0
    self.spTb1Speed=0
    self.spTb2Speed=0
    self.spTb3Speed=0
    self.isStop1=true
    self.isStop2=true
    self.isStop3=true
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    for i=1,3 do
        self:fuwei(self.answerArr[i],self["spTb"..i])
        self.lineTb[i][1]:setVisible(false)
        self.lineTb[i][2]:setVisible(false)
    end
    self.answerArr = {}
    if self.reward then
        if self.isChangeDataOld then
            FormatItem2(self.reward,false,true)
        else
            FormatItem2(self.reward,true,true)
        end
    end
    -- self.fl_glow:setVisible(false)
    self.leftFl:setVisible(false)
    self.rightFl:setVisible(false)
    if self.vo.isBigShow == 1 then  --大奖特效
        self:showFlGlAni(self.fl_glow)
    end
    self.light1:setVisible(false)
    self.light2:setVisible(false)
    self.bgLayer:stopAllActions()
    local de = CCDelayTime:create(1)
    local cb1 = CCCallFunc:create(function() 
        self:updateUI()
    end)
    local seq = G_getActionSequence({de,cb1})
    self.bgLayer:runAction(seq)
end


function acLpbxDialog:fastTick(dt)
    if self.state == 2 then
        if self.answerArr ~= nil then
          self:moveSp(dt)
        end
    elseif self.state == 3 then
        self:stopPlayAnimation()
    end
end

function acLpbxDialog:moveSp(dt)
    self.moveDis=self.moveDis+1
    for i=1,3 do
      if self.moveDis>self.moveDisNum and self["isStop"..i]==false then
        if self.moveDis%50==0 then
              self["spTb"..i.."Speed"]=self["spTb"..i.."Speed"]-1        
          if self["spTb"..i.."Speed"]<=1 then
              self["spTb"..i.."Speed"]=1
          end
        end
      end
    end
    for i=1,3 do
        for k,v in pairs(self["spTb"..i]) do
            v.sp:setPosition(ccp(v.sp:getPositionX(),v.sp:getPositionY()-self["spTb"..i.."Speed"]))
            -- v.sp:setPositionY(v.sp:getPositionY() - 300 * dt)
            
            if v.sp:getPositionY()<= -self.offsetY then -- 位置到最下面隐藏的位置后，需要把位置调到最上面
                local key = k - 1
                if key==0 then
                    key = self.maxRow
                end
                v.sp:setPositionY(self["spTb"..i][key].sp:getPositionY()+120)
            end
            local y = v.sp:getPositionY()
            if self.moveDis>self.moveDisNum and v.id==self.answerArr[i] and (y == self.selectPositionY)  and self["isStop"..i]== false then
                self["isStop"..i] = true
                self["spTb"..i.."Speed"] = 0
                self:fuwei(v.id,self["spTb"..i])
                local str = self.isChangeDataOld and "ac_lpbx_gj_eff_" or "ac_lpbx_dj_eff_"
                local sc1 = 100 / v.sp:getContentSize().width
                local sc = CCScaleTo:create(0.7,sc1)
                local cb = CCCallFunc:create(function() 
                    self.lineTb[i][1]:setVisible(false)
                    self.lineTb[i][2]:setVisible(false)
                end)
                local de = CCDelayTime:create(1.2)
                local cb1 = CCCallFunc:create(function() 
                    if self["isStop1"]==true and self["isStop2"]==true and self["isStop3"]==true then
                        self.state = 3
                        self.moveDis = 0
                    end
                end)
                local seq = G_getActionSequence({sc,cb,de,cb1})
                v.sp:runAction(seq)
                G_addOneEff(v.sp, ccp(G_getW(v.sp) / 2,G_getH(v.sp) / 2), 8,str, {delayTime1 = 0.7,isOne = true,delay = 0.1,scale=1 / sc1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end
end
-- 1  1-2 2—3 3—4 4-5 5-0 6-1
-- 2  1-1 2-2 3-3 4-4 5-5 6-0
-- 3  1-0 2-1 3-2 4-3 5-4 6-5
-- 4  1-5 2-0 3-1 4-2 5-3 6-4
-- 5  1-4 2-5 3-0 4-1 5-2 6-3
-- 6  1-3 2-4 3-5 4-0 5-1 6-2

function acLpbxDialog:fuwei(idx,tb)
    local max = self.maxRow -- 一最大行数
    local arr = {
        {2,3,4,5,0,1},
        {1,2,3,4,5,0},
        {0,1,2,3,4,5},
        {5,0,1,2,3,4},
        {4,5,0,1,2,3},
        {3,4,5,0,1,2},
    }
    if not idx then
        return 
    end
    
    local startKey = 3 - idx 
    if startKey < 0 then
        startKey = startKey  + max
    end
    for k,v in pairs(tb) do
        -- local key = arr[idx][k]
        local key = startKey 
        if key == max then
            key = key - max
            startKey = 0 
        end
        startKey = startKey + 1
        local y = self.offsetY + key * (self.itemHeight+ self.itemSpacing )
        v.sp:setPositionY(y)
    end
end

function acLpbxDialog:checkAnswer(pic)
    local keys = {}
    for key, value in pairs(pic) do
        local rd = FormatItem(value,nil,true)[1]
        keys[key] = {key = rd.key,num = rd.num}
    end
    for key, value in pairs(self.taskData) do
        for _k, _v in pairs(value) do
            if _v.key == keys[key].key and _v.num == keys[key].num then
                self.answerArr[key] = _k
            end
        end
    end
    if SizeOfTable(self.answerArr) < 3 then
        -- G_showTipsDialog("抽奖结果出错")
        -- G_dayin(pic)
    end
    local a = 1
end

function acLpbxDialog:showFlAni(sp,type)
    local dTime = 0.4
    local xPos = {{59,177},{577,446}}
    local x1,x2= xPos[type][1],xPos[type][2]
    local function setPos(sp,pos,rotate)
        local function cbFunc()
            if G_isNull(sp) then
                do return end
            end
            sp:setPosition(pos)
            if rotate then
                sp:setRotation(rotate)
            end
        end
        local cb = CCCallFunc:create(cbFunc)
        return cb
    end
    sp:setVisible(true)
    sp:stopAllActions()
    local delay = CCDelayTime:create(dTime)
    local cb0 = setPos(sp,ccp(x1,G_SH - 733),0)
    local cb1 = setPos(sp,ccp(x1,G_SH - 596))
    local cb2 = setPos(sp,ccp(x1,G_SH - 458))
    local cb3 = setPos(sp,ccp(x1,G_SH - 321))
    local cb4 = setPos(sp,ccp(x2,G_SH - 250),90)
    local seq = G_getActionSequence({cb0,delay,cb1,delay,cb2,delay,cb3,delay,cb4,delay})
    sp:runAction(CCRepeatForever:create(seq))
end

function acLpbxDialog:showFlGlAni(sp)
    local function showOpi(sp,value)
        local function cbFunc()
            if G_isNull(sp) then
                do return end
            end
            sp:setOpacity(value)
        end
        local cb = CCCallFunc:create(cbFunc)
        return cb
    end
    sp:setVisible(true)
    sp:stopAllActions()
    local op1 = showOpi(sp,0)
    local f1 = CCFadeIn:create(0.2)
    local f2 = CCFadeOut:create(0.2)
    local seq = G_getActionSequence({op1,f1,f2,f1,op1})
    -- sp:runAction(CCRepeatForever:create(seq))
    sp:runAction(seq)
end


function acLpbxDialog:dispose()
    G_rp("public/acLpbx/acLpbx")
    G_rp("public/acQcbs/acQcbs")       --抽奖记录图标
    G_rp("public/acFtyx/acFtyx1")
    G_rj("public/acLpbx/ac_lpbx_bg1.jpg")
    G_rj("public/acLpbx/ac_lpbx_bg2.jpg")
    G_rj("public/acLpbx/ac_lpbx_prop_mask.png")
    G_rj("public/acLpbx/ac_lpbx_bk_line1.png")
    G_rj("public/acLpbx/ac_lpbx_bk_line2.png")
    G_rj("public/acLpbx/ac_lpbx_bk_gl.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
