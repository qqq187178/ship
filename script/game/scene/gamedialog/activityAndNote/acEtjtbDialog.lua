acEtjtbDialog=commonDialog:new()

function acEtjtbDialog:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    G_ap("public/acEtjtb/acEtjtb") 
    G_ap("public/acEtjtb/acEtjtbEffect1") 
    G_ap("public/acEtjtb/acEtjtbEffect2") 
    G_ap("public/acEtjtb/acEtjtbEffect3") 
    G_ap("public/acXygj/acXygjImage")    -- 购买途径用到的图片
    self.curIdx = nil
    self.isMove = false
    self.gridNodeArr = {}  --格子数组
    self.midPoint = {3,3}  --当前位置
    self.rolePos = {3,3}   --主角固定位置
    self.hlbgArr = {}      --海浪背景
    self.rectArr = {}      --指引绿框数组
    self.outTzdGrid = {}   --可视区域外的探照灯格子
    self.tzdZyArr = {}     --探照灯方向标
    self.miwuGridNode = {}
    self.showFadeToNodeArr = {}  --闪烁云的数组
    self.troopsType = G_FIGHT_TYPE_ETJTB
	return nc
end	

function acEtjtbDialog:initBg()
    self.vo = acEtjtbVoApi:getAcVo()
    self.bkgH = G_SH
    if G_SH < 1136 then
        self.bkgH = 1136
    else
        self.bkgH = G_SH
    end
    local bkg = LuaCCScale9Sprite:create("public/acEtjtb/ac_etjtb_bg.png",CCRect(0, 0, 640, 557),CCRect(G_SW / 2,460, 10, 70),function()end)
    bkg:setContentSize(CCSizeMake(G_SW,self.bkgH - 75))
    bkg:setAnchorPoint(ccp(0,0))
    bkg:setPosition(ccp(0,0))
    self.bkg= bkg
    self.bgLayer:addChild(bkg,3)

    local timeBg = G_addScale9Sp(self.bgLayer, ccp(G_SW / 2,G_SH - 122.5), "ac_etjtb_timef.png", CCRect(20,40,1,1), CCSizeMake(G_SW,95), {anchorCcp=ccp(0.5,0.5),childNum = 6} )
    
    self.tzdZyLayer=CCLayer:create()
    self.tzdZyLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.tzdZyLayer:setPosition(0,0)
    self.bgLayer:addChild(self.tzdZyLayer,5)

    --彩虹遮照
    local JH = self.bkgH - 75 - 422
    local JscaleX = G_SW / 512
    local JscaleY = JH / 512
    local lup = G_addSp(self.bgLayer,ccp(0,JH),"ac_etjtb_zsy_zs.png",{childNum = 2,anchorCcp = ccp(0,1)})
    local ldw = G_addSp(self.bgLayer,ccp(0,0),"ac_etjtb_zsy_zx.png",{childNum = 2,anchorCcp = ccp(0,0)})
    local rup = G_addSp(self.bgLayer,ccp(G_SW,JH),"ac_etjtb_zsy_ys.png",{childNum = 2,anchorCcp = ccp(1,1)})
    local rdw = G_addSp(self.bgLayer,ccp(G_SW,0),"ac_etjtb_zsy_yx.png",{childNum = 2,anchorCcp = ccp(1,0)})
    local caihong = G_addSp(self.bgLayer,ccp(G_SW / 2, JH - 160),"ac_etjtb_ch.png",{childNum = 2,anchorCcp = ccp(0.5,0.5)})
    local jbMaks = G_addSp_noPlist(self.bgLayer, "public/acEtjtb/ac_etjtb_rect.png", ccp(0,0), {scale = 1.25,anchorCcp=ccp(0,0),childNum = 2})
    jbMaks:setScaleX(JscaleX)
    jbMaks:setScaleY(JscaleY)

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.rewardLayer:setPosition(0,0)
    self.bgLayer:addChild(self.rewardLayer)
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,18))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 96))
    self.bgLayer:addChild(timeTips,6)

    local vo= acEtjtbVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
    local messageLabel=GetTTFLabel(timeStr,G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_SH-115))
    self.bgLayer:addChild(messageLabel,6)

    local tb = {paramTb = {}, anchorCcp = ccp(1, 0.5),childNum = 6}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH-105), 8, "ac_etjtb_info_des",tb)
end  

function acEtjtbDialog:initView()
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_top_bg.png",CCRect(168, 1, 4, 79),function() end)
    dialogBg:setContentSize(CCSize(G_SW,80))
    dialogBg:setAnchorPoint(ccp(0,0))
    dialogBg:setPosition(0,G_SH - 80)
    self.bgLayer:addChild(dialogBg,6)
    self.bgLayer:reorderChild(self.closeBtn,7)
    self.bgLayer:reorderChild(self.titleLabel,7)

    local proBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(160,25)
    proBg:setContentSize(rect)
    proBg:setOpacity(200)
    proBg:setAnchorPoint(ccp(0.5,0.5))
    proBg:setPosition(ccp(530,self.bkgH - 340))
    self.bgLayer:addChild(proBg,20)
    self.proNUm = G_addLb(proBg,ccp(80,12.5),"",G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})

    local function addFunc()
        local waysTb = self.vo.acCfg.getActive
        local function closeProp()
            self.proNUm:setString(FormatNumber(self.vo.p1))
        end
        acEtjtbVoApi:showEtjPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "etjtb", waysTb,closeProp)
    end
    local addProbtn = G_addBtn(proBg,self.layerNum,ccp(155,12.5),"","newUI_plus1.png","newUI_plus1.png",addFunc,{scale = 0.9,anchorCcp = ccp(0.5,0.5),touchNum = 5})
    
    local rd1 = FormatItem(self.vo.acCfg.acProp1, nil, true)
    local addIcon,iconScale1,iconBg1= G_getItemIcon(rd1[1],50,true,self.layerNum + 10)
    addIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 20)
    iconBg1:setVisible(false)
    addIcon:setAnchorPoint(ccp(0.5,0.5))
    addIcon:setPosition(ccp(0,12.5))
    proBg:addChild(addIcon)

    --海域标题
    local bkg = self.bkg
    local bH = G_getH(bkg)
    self.hyTitle = G_addWrapLb(bkg, ccp(110,bH - 283),"",G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,fColor = ccc3(62,151,197)})
   
    --下一层图标
    local function nextFucn()

    end
    local nextFloor = G_addBtn(bkg,self.layerNum,ccp(65,bH - 360),"","ac_etjtb_prof.png","ac_etjtb_prof.png",nextFucn,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local rdNext = FormatItem(self.vo.acCfg.acProp3, nil, true)
    local nextIcon,nextIconScale,nextIconBg= G_getItemIcon(rdNext[1],70,true,self.layerNum + 10,nil,nil,nil,nil,nil,nil,nil,nil,true,nil,nil,true)
    nextIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 20)
    nextIconBg:setVisible(false)
    nextIcon:setAnchorPoint(ccp(0.5,0.5))
    nextIcon:setPosition(ccp(G_getW(nextFloor) / 2,G_getH(nextFloor) / 2))
    nextFloor:addChild(nextIcon)

    -- self.nextIcon = G_addSp(nextFloor,ccp(G_getW(nextFloor) / 2,G_getH(nextFloor) / 2),"commonPropIcon_etjtb_p3.png",{anchorCcp = ccp(0.5,0.5),scale = 0.7})
    -- self.nextFloor = nextFloor
    --查看探照灯类型
    local function tzdxkFucn()
        self:clickTzdBack("ck")
    end
    local tzdcs = G_addBtn(bkg,self.layerNum,ccp(155,bH - 360),"","ac_etjtb_prof.png","ac_etjtb_prof.png",tzdxkFucn,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local tzd = G_addSp(tzdcs,ccp(G_getW(tzdcs) / 2,G_getH(tzdcs) / 2),"ac_etjtb_pro_tzd.png",{anchorCcp = ccp(0.5,0.5),scale = 0.7})
    self.tzdNUm = G_addLb(tzdcs,ccp(G_getW(tzdcs),0),"",G_getLS(18,16),{anchorCcp = ccp(1,0)})
   
    --探照灯道具提示 p2Limit
    local str = getlocal("ac_etjtb_tzd_tips",{self.vo.acCfg.p2Limit})
    local tzdTips = G_addWrapLb(bkg, ccp(235,bH - 283),str,G_getLS(20,16),200,{anchorCcp=ccp(0,0.5),lbType = "left",childNum = 6,fColor = ccc3(62,151,197)})

     --探照灯道具1
     local function openTzdFunc(idx)
        self:openTzdBack(idx)
    end
    local tzdProp1 = G_addBtn(bkg,self.layerNum,ccp(275,bH - 360),"","ac_etjtb_prof.png","ac_etjtb_prof.png",openTzdFunc,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5,tag = 1})
    -- self.tzd1 = G_addSp(tzdProp1,ccp(G_getW(tzdProp1) / 2,G_getH(tzdProp1) / 2),"ac_etjtb_pro_tzd.png",{anchorCcp = ccp(0.5,0.5),scale = 0.7})
    self.tzdProp1 = tzdProp1
    --探照灯道具2
    local tzdProp2 = G_addBtn(bkg,self.layerNum,ccp(365,bH - 360),"","ac_etjtb_prof.png","ac_etjtb_prof.png",openTzdFunc,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5,tag = 2})
    self.tzdProp2 = tzdProp2
    -- self.tzd2 = G_addSp(tzdProp2,ccp(G_getW(tzdProp2) / 2,G_getH(tzdProp2) / 2),"ac_etjtb_pro_tzd.png",{anchorCcp = ccp(0.5,0.5),scale = 0.7})
    --奖励预览
    local sc = 0.75
    local rtips = G_addWrapLb(bkg, ccp(G_SW - 115,bH - 315),getlocal("ac_sykt_jlyl"),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,fColor = ccc3(62,151,197)})
    local rd1 = G_addBtn(bkg,self.layerNum,ccp(G_SW - 95,bH - 368),"","ac_etjtb_prof.png","ac_etjtb_prof.png",function() end,{scale =sc,anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local rd2 = G_addBtn(bkg,self.layerNum,ccp(G_SW - 95 - 74,bH - 368),"","ac_etjtb_prof.png","ac_etjtb_prof.png",function() end,{scale =sc,anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    self.rdIcon1 = rd1
    self.rdIcon2 = rd2
   
    local function rdFunc()
        self:clickPreReward()
    end
    local rdBtn = G_addBtn(bkg,self.layerNum,ccp(G_SW - 45,bH - 365),"","ac_etjtb_jlyl.png","ac_etjtb_jlyl.png",rdFunc,{anchorCcp = ccp(0,0.5),childNum = 6,touchNum = 5})

    self.rBtnBg = G_addScale9Sp(bkg, ccp(G_SW-90,bH - 440), "ac_etjtb_rbtn_f.png", CCRect(20,20,1,1), CCSizeMake(65,325), {childNum = 5,anchorCcp=ccp(0,1)} )

    --任务
    local function taskFunc()
        self:clickTask()
    end
    local taskBtn = G_addBtn(bkg,self.layerNum,ccp(G_SW - 55,self.bkgH- 556),"","ac_etjtb_task.png","ac_etjtb_task.png",taskFunc,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local taskLb = G_addWrapLb(taskBtn, ccp(G_getW(taskBtn) / 2 - 3,-10),getlocal("ac_etjtb_task_pop_title"),G_getLS(20,16),G_getW(taskBtn),{isBold = true,anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,}) --fColor = ccc3(206,113,13)
    self.taskRed= G_addSp(taskBtn,ccp(G_getW(taskBtn) - 10,G_getH(taskBtn) - 10),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})

    --自动探索
    local function autoFunc()
        self:autoTsDialog()
    end
    local autoBtn = G_addBtn(bkg,self.layerNum,ccp(G_SW - 57,self.bkgH - 658),"","ac_etjtb_btn_zdts.png","ac_etjtb_btn_zdts.png",autoFunc,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local autoBtnLb = G_addWrapLb(autoBtn, ccp(G_getW(autoBtn) / 2 - 3,-10),getlocal("ac_etjtb_btn_auto"),G_getLS(20,16),G_getW(autoBtn),{isBold = true,anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,}) --fColor = ccc3(66,141,194)
    
    --buff
    local function buffFunc()
        self:buffPreDialog()
    end
    local buffBtn = G_addBtn(bkg,self.layerNum,ccp(G_SW - 57,self.bkgH - 760),"","ac_etjtb_btn_buff.png","ac_etjtb_btn_buff.png",buffFunc,{anchorCcp = ccp(0.5,0.5),childNum = 6,touchNum = 5})
    local buffBtnLb = G_addWrapLb(buffBtn, ccp(G_getW(buffBtn) / 2 - 3,-10),getlocal("ac_etjtb_btn_buff"),G_getLS(20,16),G_getW(buffBtn),{isBold = true,anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 6,}) --fColor = ccc3(71,149,51)
    self.buffBtn = buffBtn
    --遮照  
    local function maskFunc()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),maskFunc)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    local rect=CCSizeMake(G_SW,500)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,G_SH -500 ))
    self.bgLayer:addChild(touchDialogBg,20)
end

function acEtjtbDialog:showCompleted()
    local function etjtbRefreshCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.etjtb then
            acEtjtbVoApi:updateData(sData.data.etjtb)
            self:initView()
            self:refreshMapLayer()
        end
    end
    socketHelper:etjtb_refresh(etjtbRefreshCallBack)
end

function acEtjtbDialog:refreshMapLayer()
    self.curCfg = acEtjtbVoApi:getCfgByFloor()
    self.midPoint = G_clone(self.vo.curp)
    local ischooseReward = acEtjtbVoApi:isChooseReward()
    if not ischooseReward then  --如果还没选择奖励 先选择奖励
        self:chooseReward(callback)
    end

    local drawData = acEtjtbVoApi:getNPData()  --如果开过奖励
    local size = SizeOfTable(drawData)
    if size > 0 then
        self:showDrawDialog()
    end
    -- self:showDrawDialog()
    self:createMap()
    self:tzdIsRect()
    self:createZY()
    self:createRewardPre()
    self:setMapLayerPos()   --根据当前坐标更新地图位置
end

function acEtjtbDialog:createRewardPre()
    self.rdIcon1 = tolua.cast(self.rdIcon1, "CCMenuItemSprite")
    self.rdIcon2 = tolua.cast(self.rdIcon2, "CCMenuItemSprite")
    if self.rdIcon1 then
        local node1 =  self.rdIcon1:getChildByTag(1001)
        if node1 then
            node1:removeFromParentAndCleanup(true)
        end
    end
    if self.rdIcon2 then
        local node2 = self.rdIcon2:getChildByTag(1002)
        if node2 then
            node2:removeFromParentAndCleanup(true)
        end
    end
    local rd = acEtjtbVoApi:getMainRewardData()
    local icon1,iconScale1,iconBg1= G_getItemIcon(rd[1],80,true,self.layerNum + 1)
    local icon2,iconScale2,iconBg2= G_getItemIcon(rd[2],80,true,self.layerNum + 1)
    self.rdIcon1:addChild(icon1)
    self.rdIcon2:addChild(icon2)
    icon1:setTag(1001)
    icon2:setTag(1002)
    iconBg1:setVisible(false)
    iconBg2:setVisible(false)
    icon1:setAnchorPoint(ccp(0.5,0.5))
    icon2:setAnchorPoint(ccp(0.5,0.5))
    icon1:setPosition(ccp(40,40))
    icon2:setPosition(ccp(40,40))
end

function acEtjtbDialog:createRewardTzd()
    self.tzdProp1 = tolua.cast(self.tzdProp1, "CCMenuItemSprite")
    self.tzdProp2 = tolua.cast(self.tzdProp2, "CCMenuItemSprite")
    if self.tzdProp1 then
        local node1 =  self.tzdProp1:getChildByTag(2001)
        if node1 then
            node1:removeFromParentAndCleanup(true)
        end
    end
    if self.tzdProp2 then
        local node2 = self.tzdProp2:getChildByTag(2002)
        if node2 then
            node2:removeFromParentAndCleanup(true)
        end
    end
    if self.vo.ls[1] then
        local rd1 = FormatItem(self.vo.ls[1], nil, true)
        local icon1,iconScale1,iconBg1= G_getItemIcon(rd1[1],80,true,self.layerNum + 1)
        icon1:setTag(2001)
        iconBg1:setVisible(false)
        icon1:setAnchorPoint(ccp(0.5,0.5))
        icon1:setPosition(ccp(40,40))
        self.tzdProp1:addChild(icon1)
    end
    if self.vo.ls[2] then
        local rd2 = FormatItem(self.vo.ls[2], nil, true)
        local icon2,iconScale2,iconBg2= G_getItemIcon(rd2[1],80,true,self.layerNum + 1)
        self.tzdProp2:addChild(icon2)
        icon2:setTag(2002)
        iconBg2:setVisible(false)
        icon2:setAnchorPoint(ccp(0.5,0.5))
        icon2:setPosition(ccp(40,40))
    end
end

--创建地图
function acEtjtbDialog:createMap()
    self.col = self.curCfg.map[2][1]  --列
    self.row = self.curCfg.map[2][2]  --行
    local spacing = 0           --间距
    local gridWidth = 128       --格子宽高
    self.spacing = spacing
    self.gridWidth = gridWidth
    local offsetY = gridWidth / 2 --(self.row * gridWidth) + ((self.row - 1) * spacing) - gridWidth / 2 
    local offsetX = gridWidth / 2
    local miwu = 2 * (gridWidth + spacing)
    local mapW = (self.row + 4) * (gridWidth + spacing)
    local mapH = (self.col + 4) * (gridWidth + spacing)

    if self.batchNode then
        self.batchNode:removeFromParentAndCleanup(true)
        self.batchNode = nil
    end

    if self.hlBgLayer then
        self.hlBgLayer:removeFromParentAndCleanup(true)
        self.hlBgLayer = nil
    end

    if self.mapLayer then
        self.mapLayer:removeFromParentAndCleanup(true)
        self.mapLayer = nil
    end

    self.mapLayer=CCLayer:create()
    -- self.mapLayer=CCLayerColor:create(ccc4(255,0,0,255))
    self.mapLayer:setAnchorPoint(ccp(0,0))
    self.mapLayer:setContentSize(CCSizeMake(mapW,mapH))
    self.mapLayer:setPosition(-miwu,-miwu)
    self.rewardLayer:addChild(self.mapLayer)

    self.hlBgLayer=CCLayer:create()
    self.hlBgLayer:setAnchorPoint(ccp(0,0))
    self.hlBgLayer:setContentSize(CCSizeMake(mapW,mapH))
    self.hlBgLayer:setPosition(0,0)
    self.mapLayer:addChild(self.hlBgLayer,1)

    self.batchNode = CCSpriteBatchNode:create("public/acEtjtb/acEtjtb.pvr.ccz")
    self.batchNode:setAnchorPoint(ccp(0,0))
    self.batchNode:setContentSize(CCSizeMake(mapW,mapH))
    self.batchNode:setPosition(0,0)
    self.mapLayer:addChild(self.batchNode,2)
    
    --创建迷雾
    local mr = self.row + 4
    local mc = self.col + 4
    for i=1,mr do
        for j=1,mc do
            local miwuyun
            local x = (j-1) * (gridWidth + spacing) + offsetX
            local y = offsetY + (i-1) * (gridWidth + spacing)
            if not self.miwuGridNode[i] then
                self.miwuGridNode[i] = {}
            end
            if i > 2 and i< mr - 1 then   --避开格子区域
                if j < 3 or j > mc - 2 then
                    miwuyun = G_addSp(self.batchNode,ccp(x,y),"ac_etjtb_zzy1.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
                    miwuyun:setBatchNode(self.batchNode)
                    self.miwuGridNode[i][j] = {node = miwuyun}
                end
            else
                miwuyun = G_addSp(self.batchNode,ccp(x,y),"ac_etjtb_zzy1.png",{scale = 1,anchorCcp = ccp(0.5,0.5)})
                miwuyun:setBatchNode(self.batchNode)
                self.miwuGridNode[i][j] = {node = miwuyun}
            end
        end
    end

    local function gridfunc(p1,p2,idx)
        self:clickGrid(idx)
    end
    local num = 1
    for i=1,self.row do
        for j=1,self.col do
            local x = (j-1) * (gridWidth + spacing) + offsetX + miwu
            local y = miwu + offsetY + (i-1) * (gridWidth + spacing)
            local gridNode = CCNode:create()
            gridNode:setAnchorPoint(ccp(0.5,0.5))
            gridNode:setPosition(x,y)
            gridNode:setContentSize(CCSizeMake(gridWidth,gridWidth))
            local grid = G_addSp(gridNode, ccp(gridWidth / 2,gridWidth / 2), "iconBg_blue.png", {tag = num,layerNum=self.layerNum, touchNum=2, callFun=gridfunc, anchorCcp=ccp(0.5,0.5), childNum=1})
            -- local grid,gridMenu = G_addBtn(gridNode,self.layerNum,ccp(gridWidth / 2,gridWidth / 2),"","iconBg_blue.png","iconBg_blue.png",gridfunc,{scale = 1.28,anchorCcp = ccp(0.5,0.5),tag = num,touchNum = 2})
            grid:setVisible(false)
            if not self.gridNodeArr[i] then
                self.gridNodeArr[i] = {}
            end
            local cloud = G_addSp(self.batchNode,ccp(x,y),"ac_etjtb_zzy.png",{anchorCcp = ccp(0.5,0.5)})
            cloud:setBatchNode(self.batchNode)
            local gLb = G_addLb(gridNode,ccp(gridWidth / 2,gridWidth / 2),i .. "-" .. j,22,{anchorCcp = ccp(0.5,0.5),fColor = ccc3(255,0,0)})
            gLb:setVisible(false)
            self.gridNodeArr[i][j] = {node = gridNode,grid = grid,gridMenu = gridMenu,cloud = cloud,tag = num}
            num = num + 1
            self.mapLayer:addChild(gridNode,2)
        end
    end
    local pos = (self.rolePos[1] * gridWidth) + ((self.rolePos[1]) * spacing) - gridWidth / 2
    self.role = G_addSp(self.rewardLayer,ccp(pos,pos),"ac_etjtb_role.png",{anchorCcp = ccp(0.5,0.5)})
   
    for i=1,4 do
        local rect = G_addSp(self.mapLayer,ccp(0,0),"ac_etjtb_szrect.png",{anchorCcp = ccp(0.5,0.5),childNum = 10})
        self.rectArr[i] = rect
        self:showFadeTo(rect)
        rect:setVisible(false)
    end
    
   
    self:createbgBL()       --创建地图背景
    self:updateView()       --刷新界面信息
    self:showRect()         --显示指引
    self:initGridNode()     --刷新格子信息
end

function acEtjtbDialog:showFadeTo(node)
    local o = 255 * 0.05
    local o1 = 255 * 0.3
    local o2 = 255 * 0.7
    local o3 = 255 * 1
    local fade = CCFadeTo:create(0.5,o)
    local fade1 = CCFadeTo:create(0.5,o1)
    local fade2 = CCFadeTo:create(0.5,o2)
    local fade3 = CCFadeTo:create(0.5,o3)
    local carray2=CCArray:create()
    carray2:addObject(fade)
    carray2:addObject(fade1)
    carray2:addObject(fade2)
    carray2:addObject(fade3)
    local seq = CCSequence:create(carray2)
    local repeatForever = CCRepeatForever:create(seq)
    node:runAction(repeatForever)
end

function acEtjtbDialog:initGridNode()
    for key, value in pairs(self.gridNodeArr) do
        for k1, v1 in pairs(value) do
            local data = acEtjtbVoApi:getCurGridData(key,k1)
            if data[2] == 1 then
                v1.cloud:setVisible(false)
            elseif data[2] == 0 then
                v1.cloud:setVisible(true)
            end
            self:addTsIcon(v1.tag)
        end
    end
end

--刷新界面
function acEtjtbDialog:updateView()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== false then
        return 
    end

    --第几海域
    self.hyTitle = tolua.cast(self.hyTitle,"CCLabelTTF")
    if self.hyTitle then    
        self.hyTitle:setString(getlocal("ac_etjtb_map_title",{self.vo.f}))
    end
    --道具数量
    self.proNUm:setString(FormatNumber(self.vo.p1))
    --探照灯数量
    local num = self.curCfg.p2CellNums - acEtjtbVoApi:getReceivedTzdNum()
    self.tzdNUm:setString(num ..  "/" .. self.curCfg.p2CellNums)
    -- --下一层
    -- if self.nextIcon then           --刷新下一层图标
        
    -- end

    --任务红点
    self:refreshTaskRed()

    local size = SizeOfTable(self.vo.b) 
    self.buffBtn:setVisible(size > 0)
    if size > 0 then
        self.rBtnBg:setContentSize(CCSizeMake(65,325))
    else
        self.rBtnBg:setContentSize(CCSizeMake(65,325 - 100))
    end

    --刷新探照灯图标
    self:createRewardTzd()
end

function acEtjtbDialog:refreshTaskRed()
     local able = acEtjtbVoApi:getTaskRed()
     self.taskRed:setVisible(able)
end

--创建探照灯的方向标
function acEtjtbDialog:createZY()
    for key, value in pairs(self.tzdZyArr) do
        value:setVisible(false)
    end

    for key, value in pairs(self.outTzdGrid) do
        local zx,zy= self:getTzdZyPos(value.node)
        -- if value.col == 1 and zx <= 60 then
        --     zx = zx + 256
        -- end
        local tzdzy
        if not self.tzdZyArr[key] then
            tzdzy = G_addSp(self.tzdZyLayer,ccp(zx,zy),"ac_etjtb_tzdf.png",{noTouch = true,anchorCcp = ccp(0.5,0.5),tag = 333,childNum = 30})
            local tzd = G_addSp(tzdzy,ccp(G_getW(tzdzy) / 2,G_getH(tzdzy) / 2),"ac_etjtb_pro_tzd.png",{noTouch = true,scale = 0.5,anchorCcp = ccp(0.5,0.5),tag = 333})
            local gLb = G_addLb(tzdzy,ccp(G_getW(tzdzy) / 2 ,G_getW(tzdzy) / 2),value.row .. "-" .. value.col,40,{anchorCcp = ccp(0.5,0.5),fColor = ccc3(0,255,0)})
            -- local ang = G_addLb(tzdzy,ccp(G_getW(tzdzy) / 2 - 30,G_getW(tzdzy) / 2 - 30),"",40,{anchorCcp = ccp(0.5,0.5),fColor = ccc3(0,255,0)})
            self.tzdZyArr[key] = tzdzy
            gLb:setVisible(false)
        else
            tzdzy = self.tzdZyArr[key]
        end
        if tzdzy then
            tzdzy:setVisible(true)
            tzdzy:setPosition(zx,zy)
            local posA = tzdzy:convertToWorldSpaceAR(ccp(0, 0))
            local posb = value.node:convertToWorldSpaceAR(ccp(0, 0))
            local x,y,rotation = self:getAngleBetweenPoints(posA,posb)
            tzdzy:setRotation(rotation)
            if x > 0 then
                tzdzy:setFlipX(false)
            else
                tzdzy:setFlipX(true)
            end
            -- if y > 0 then
            --     tzdzy:setFlipY(false)
            -- else
            --     tzdzy:setFlipY(true)
            -- end
        end
    end
end

function acEtjtbDialog:getTzdZyPos(node)
    --704 448
    local row,col = self.midPoint[1],self.midPoint[2]
    local p1x,p1y = self.gridNodeArr[self.midPoint[1]][self.midPoint[2]].node:getPosition()
    --576 832
    local d1x,d1y = node:getPosition()
    local p2x,p2y = d1x,p1y        --576 448
    local d2x,d2y = d1x,d1y+ 50    --576 882
    local p1 = {x = p1x,y = p1y}   --704 448 
    local d1 = {x = d1x,y = d1y}   --576 832 
    local p2 = {x = p2x,y = p2y}   --576 448 
    local d2 = {x = d2x,y = d2y}   --576 882 
    local px,py = self:getIntersectionPoint(p1, d1, p2, d2)  --832 576
    -- local px = intersection.x      --832
    -- local py = intersection.y      --64
    if not px and not py then      --平行
        px = d1x
        py = d1y
    end
    local mx,my = self.mapLayer:getPosition() ---384 -128
    local zx = px + mx                        --448 0
    local zy = py + my
    local MH = self.bkgH - 75 - 422
    if zx > G_SW then
        zx = G_SW - 60  -- 60是方向标尺寸的一半
    end
    if zy > MH then
        zy = MH - 60
    end
    if zx < 60 then
        zx = 60
    end
    if zy < 60 then
        zy = 60
    end
    return zx,zy
end

function acEtjtbDialog:tzdIsRect()
    self.outTzdGrid = {}
    for key, value in pairs(self.gridNodeArr) do
        for k1, v1 in pairs(value) do
            local data = acEtjtbVoApi:getCurGridData(key,k1)
            if data[1] == 6 and  data[4] == 0 then
                local px,py = self:getGridPosByWorld(v1.node)
                if py > G_SW or py< 0 or px > G_SW or px < 0 then
                    self.outTzdGrid[#self.outTzdGrid+1] = {row = key,col = k1,node = v1.node}
                end
            end
        end
    end
end

function acEtjtbDialog:getGridPosByWorld(node)
    local x,y = node:getPosition()
    local mx,my = self.mapLayer:getPosition()
    local px = x + mx
    local py = y + my
    return px,py
end

function acEtjtbDialog:getAngleBetweenPoints(p1, p2)
    local v1 = { x= p1.x, y= p1.y };
    local v2 = { x= p2.x, y= p2.y };
    local x = v1.x - v2.x 
    local y = v1.y - v2.y;
    local degree = math.deg(math.atan2(y,x))
    if degree < 0 then
        degree = degree + 360
    end
    degree = degree + 90
    return x,y,-degree;
end

function acEtjtbDialog:showRect()
    local offsetArr =  {
        {1,0},
        {0,-1},
        {-1,0},
        {0,1},
    }
    for i=1,#offsetArr do
        local point = offsetArr[i]
        local s_row = point[1] + self.vo.curp[1]
        local s_col = point[2] + self.vo.curp[2]
        local gridData = acEtjtbVoApi:getCurGridData(s_row,s_col)
        if gridData then
            local node = self.gridNodeArr[s_row][s_col]
            if gridData[2] == 0 then            --未走过 可以点亮
                self.rectArr[i]:setPosition(node.node:getPosition())
                self.rectArr[i]:setVisible(true)
                -- self:showFadeTo(node.cloud)
                -- self.showFadeToNodeArr[i] = node.cloud
            elseif gridData[2] == 1 then        --已经走过 不能点亮
                self.rectArr[i]:setVisible(false)
            end
        end
    end
end

function acEtjtbDialog:closeShowFadeTo()
    -- for key, value in pairs(self.showFadeToNodeArr) do
    --     value:stopAllActions()
    --     value:setOpacity(255)
    -- end
    -- self.showFadeToNodeArr = {}

    for key, value in pairs(self.rectArr) do
        value:setVisible(false)
    end
end

--设置地图位置
function acEtjtbDialog:setMapLayerPos()
    local offsetX = 0
    local offsetY = 0
    local mid = self.gridWidth
    local row = self.midPoint[1] - self.rolePos[1] --+ self.row - 5
    local col = self.midPoint[2] - self.rolePos[2]
    if row > 0 then
        offsetY = -(row * mid)
    elseif row < 0 then
        offsetY = (math.abs(row) * mid)
    end

    if col > 0 then
        offsetX = -(col * mid)
    elseif col < 0 then
        offsetX = (math.abs(col) * mid)
    end
    local mx = offsetX - mid * 2
    local my = offsetY- mid * 2
    self.mapLayer:setPosition(mx,my)
end

--选择奖励
function acEtjtbDialog:chooseReward(callback)
    local params = {
        layerNum = self.layerNum + 1,
        closeCallBack = callback
    }
    acEtjtbVoApi:showChooseCurFloorRewardDialog(params)
end

--点击探照灯 ck查看 lq领取
function acEtjtbDialog:clickTzdBack(type,row,col)

    local function close()
        local size = SizeOfTable(self.vo.ls)
        if size >= 2 then
            G_showTipsDialog(getlocal("ac_etjtb_tzd_value_tips"))
            return 
        end
        local function pickupBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.etjtb then
                acEtjtbVoApi:updateData(sData.data.etjtb)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    FormatItem2(sData.data.etjtb.reward, true, true)
                    self:updateView()
                    self:initGridNode()
                end
            end
        end
        socketHelper:etjtb_pickup({x = row,y = col},pickupBack)
    end
    local okBack
    local title = ""
    if type == 'lq' then
        okBack = close
        title = getlocal("ac_etjtb_lqtzd_title")
    else
        okBack = function() end
        title = getlocal("ac_etjtb_cktzd_title")
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbTzdTypeDialog"
    local td = acEtjtbTzdTypeDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = title,
        noTouch = true,
        dataTb = {
            type = type,
            okCallBack = okBack
        },
    }
    td:init(initData)
end

function acEtjtbDialog:autoTsDialog()
    local able = acEtjtbVoApi:isAutoTs()
    if not able then   --没有可以探索的格子了
        G_showTipsDialog(getlocal("ac_etjtb_yjts_tips"))
        return
    end
    local cur = self.vo.p1 
    local max = acEtjtbVoApi:getAutoPropNums()
    if cur - max <= 0 then
        G_showTipsDialog(getlocal("ac_etjtb_move_tips"))
        return
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbAutoTsDialog"
    local td = acEtjtbAutoTsDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_etjtb_auto_pop_title"),
        noTouch = true,
        dataTb = {
            okCallBack = function()
                local function searChall(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.etjtb then
                        acEtjtbVoApi:updateData(sData.data.etjtb)
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            FormatItem2(sData.data.etjtb.reward, true, true)
                            -- self:refreshMapLayer()
                            self.midPoint = G_clone(self.vo.curp)
                            self:updateView()
                            self:showRect()
                            self:initGridNode()
                            self:setMapLayerPos()
                            self:delayBack(function()
                                self:showDrawDialog()
                            end)
                        end
                    end
                end
                socketHelper:etjtb_searchall(searChall)
            end
        },
    }
    td:init(initData)
end

function acEtjtbDialog:delayBack(callBack,time)
    local time = time or 0.5
    local delay=CCDelayTime:create(time)
    local callFunc1=CCCallFuncN:create(callBack)
    local acArr1=CCArray:create()
    acArr1:addObject(delay)
    acArr1:addObject(callFunc1)
    local seq1=CCSequence:create(acArr1)
    self.bgLayer:runAction(seq1)
end

function acEtjtbDialog:buffPreDialog()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbBuffDialog"
    local td = acEtjtbBuffDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_etjtb_buff_pop_title"),
        noTouch = true,
    }
    td:init(initData)
end

function acEtjtbDialog:clickPreReward()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbRewardDialog"
    local td = acEtjtbRewardDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_sykt_jlyl"),
        noTouch = true,
        closeCallBack = function() end,
    }
    td:init(initData)
end

function acEtjtbDialog:clickTask()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbTaskDialog"
    local td = acEtjtbTaskDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_etjtb_task_pop_title"),
        noTouch = true,
        closeCallBack = function() 
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                self:refreshTaskRed()
            end
        end,
    }
    td:init(initData)
end

--传送门
function acEtjtbDialog:showDrawDialog()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbDrawDialog"
    local td = acEtjtbDrawDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_etjtb_draw_title"),
        noTouch = true,
        isUseAmi = true,
        closeUseAmi = true,
        dataTb = {
            okCallBack = function ()
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    self:refreshMapLayer()
                end
            end
        },
    }
    td:init(initData)
end

--使用探照灯
function acEtjtbDialog:openTzdBack(idx)
    if not self.vo.ls[idx] then
        return 
    end
    local rd = FormatItem(self.vo.ls[idx], nil, true)
    local tzdIdx = acEtjtbVoApi:getTzdIdxInkey(rd[1].key)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbOpenTzdDialog"
    local td = acEtjtbOpenTzdDialog:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_etjtb_open_tzd_pop_title"),
        noTouch = true,
        dataTb = {
            tzdIdx = tzdIdx,
            okCallBack = function ()
                local function openTzdback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.etjtb then
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                            FormatItem2(sData.data.etjtb.reward, true, true)
                            --使用完探灯清除掉界面buff
                            local test = acEtjtbVoApi:getTzdCfgById(tzdIdx)
                            for i = 1,#test do
                                local point = test[i]
                                local s_row =  point[1] + self.vo.curp[1]
                                local s_col =  point[2] + self.vo.curp[2]
                                local gridData = acEtjtbVoApi:getCurGridData(s_row,s_col)
                                if gridData then
                                    local gridNode = self.gridNodeArr[s_row][s_col]  
                                    if gridData[1] == 4 or gridData[1] == 4 then 
                                        local buff = gridNode.node:getChildByTag(4455)
                                        if buff then
                                            buff:setVisible(false)
                                        end
                                    end
                                    if gridNode and  gridNode.cloud:isVisible() == true then
                                        local yxs = G_addOneEff(gridNode.node, ccp(G_getW(gridNode.node) / 2,G_getH(gridNode.node) / 2), 13, "xiaosan_", {isOne = true,startIdx = 1,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                    end
                                end
                            end
                            acEtjtbVoApi:updateData(sData.data.etjtb)
                            self:updateView()
                            self:initGridNode()  --使用完探照灯消散云
                            self:showRect()
                        end
                    end
                end
                socketHelper:etjtb_light(idx,openTzdback)
            end,
        }
    }
    td:init(initData)
end

--点击格子行走
function acEtjtbDialog:clickGrid(idx)
    if G_checkClickEnable()==false then
        do return end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end
    if self.isMove then
        return 
    end
    self.isMove = true
    local row,col = self:getGridPosById(idx)
    local gridData = acEtjtbVoApi:getCurGridData(row,col)
    local isable = acEtjtbVoApi:checkSearchProp() 
    if not isable and gridData[2] == 0 then    
        self.isMove = false
        G_showTipsDialog(getlocal("ac_etjtb_move_tips"))
        return
    end

    local function searchBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.etjtb then
            acEtjtbVoApi:updateData(sData.data.etjtb)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if sData.data.etjtb.reward then
                    FormatItem2(sData.data.etjtb.reward, true, true)
                end
                self.curIdx = idx
                self:startMove()
            end
        else
            self.isMove = false
        end
    end
    local able = self:checkMove(idx)
    --行走接口
    if able then
        base:addTimeOutEvent(self)
        socketHelper:etjtb_search({x = row,y = col},searchBack)
    else
        self.isMove = false
        G_showTipsDialog(getlocal("ac_etjtb_move_tips1"))
    end
end

--开始行走
function acEtjtbDialog:startMove()
    self:updateView()
    self:closeShowFadeTo()
    local row,col = self:getGridPosById(self.curIdx)
    local gNode = self.gridNodeArr[row][col]
    self:addTsIcon(self.curIdx)
    local function moveFunc()
        self:runMapLayer()
         --加宝箱或者buff的特效
        local prop
        local gridData = acEtjtbVoApi:getCurGridData(row,col)
        if gridData[1] == 2 and gridData[4] == 1 then      --飘宝箱
            prop = G_addSp(gNode.node,ccp(G_getW(gNode.node) / 2,G_getH(gNode.node) / 2),"ac_etjtb_box1.png",{anchorCcp = ccp(0.5,0.5)})
            self:delayBack(function()
                prop:removeFromParentAndCleanup(true)
                local prop1 = G_addSp(gNode.node,ccp(G_getW(gNode.node) / 2,G_getH(gNode.node) / 2),"ac_etjtb_box2.png",{tag = 222,anchorCcp = ccp(0.5,0.5)})
            end,0.2)
        elseif (gridData[1] == 4 or gridData[1] == 5) and gridData[4] == 1 then  --飘buff
            self:delayBack(function() 
                prop = G_addSp(self.role,ccp(G_getW(self.role) / 2,G_getH(self.role) / 2),"ac_etjtb_buff.png",{anchorCcp = ccp(0.5,0.5)})
                local function buffBack()
                    local moveBy = CCMoveBy:create(0.4,ccp(0,100))
                    local fade = CCFadeTo:create(0.4,0)
                    local carray=CCArray:create()
                    carray:addObject(moveBy)
                    carray:addObject(fade)
                    local spawn=CCSpawn:create(carray)
                    local carray2=CCArray:create()
                    local call2 =  CCCallFunc:create(function()
                        prop:removeFromParentAndCleanup(true)
                    end)
                    carray2:addObject(spawn)
                    carray2:addObject(call2)
                    local seq=CCSequence:create(carray2)
                    prop:runAction(seq)
                end
                local bfcx = G_addOneEff(self.role, ccp(G_getW(self.role) / 2,G_getH(self.role) / 2 + 25), 17, "BUFF_", {callBack = buffBack,isOne = true,startIdx = 2,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end,0.6)
        else
            return 
        end
    end
    if gNode and  gNode.cloud:isVisible() == true then
        gNode.cloud:setVisible(false)
        local yxs = G_addOneEff(gNode.node, ccp(G_getW(gNode.node) / 2,G_getH(gNode.node) / 2), 13, "xiaosan_", {callBack = moveFunc,isOne = true,startIdx = 1,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    else
        self:runMapLayer()
    end
end

--添加 探照灯 怪物 等icon
function acEtjtbDialog:addTsIcon(idx)
    local row,col = self:getGridPosById(idx)
    local gridData = acEtjtbVoApi:getCurGridData(row,col)
    local grid = self.gridNodeArr[row][col]         --添加icon
    if gridData[1] == 3 and gridData[5] then --怪物
        local enemy = grid.node:getChildByTag(333)
        if not enemy then
            enemy = G_addSp(grid.node,ccp(G_getW(grid.node) / 2,G_getH(grid.node) / 2),"ac_etjtb_enemy.png",{anchorCcp = ccp(0.5,0.5),tag = 333})
        end
        enemy:setVisible(gridData[5] ~= 1)
    elseif gridData[1] == 6 and gridData[4] then --探照灯
        local tzd = grid.node:getChildByTag(666)
        if not tzd then
            tzd = G_addSp(grid.node,ccp(G_getW(grid.node) / 2,G_getH(grid.node) / 2),"ac_etjtb_pro_tzd.png",{anchorCcp = ccp(0.5,0.5),tag = 666})
        end
        tzd:setVisible(gridData[4] ~= 1)
    elseif gridData[1] == 7  then --传送门
        local csm = grid.node:getChildByTag(777)
        if not csm then
            csm = G_addSp(grid.node,ccp(G_getW(grid.node) / 2,G_getH(grid.node) / 2),"commonPropIcon_etjtb_p3.png",{anchorCcp = ccp(0.5,0.5),tag = 777})
            local rota = CCRotateBy:create(0.5,20)
            local carray2=CCArray:create()
            carray2:addObject(rota)
            local seq = CCSequence:create(carray2)
            local repeatForever = CCRepeatForever:create(seq)
            csm:runAction(repeatForever)
        end
    elseif gridData[1] == 4 or gridData[1] == 5 then  --buff
        local buff = grid.node:getChildByTag(4455)
        if not buff then
            buff = G_addSp(grid.node,ccp(G_getW(grid.node) / 2,G_getH(grid.node) / 2),"ac_etjtb_buff.png",{scale = 0.9,anchorCcp = ccp(0.5,0.5),tag = 4455})
        end
        buff:setVisible(gridData[2] == 0)
    end
end

--移动结束后的回调
function acEtjtbDialog:moveBack()
    local row,col = self:getGridPosById(self.curIdx)
    local gridData = acEtjtbVoApi:getCurGridData(row,col)
    local type = gridData[1]        --格子类型
    local isSearch = gridData[2]    --是否行走过
    if type == 3 then               --怪物
        --出战弹板
        if gridData[5] == 0 or gridData[5] == -1 then    --0:未战斗 -1:战斗失败 1:战斗胜利
            local function goFight(fn, data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acEtjtbVoApi:updateData(sData.data.etjtb) 
                    local function closeResult()
                        local function callback()
                            self:updateView()
                            if sData.data.etjtb.reward then
                                self:initGridNode()
                                local js1 = G_addOneEff(self.role, ccp(60,76), 12, "jisha_", {startIdx = 0,isOne = true,delay = 1 / 30, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                local js2 = G_addOneEff(self.role, ccp(81,73), 12, "jisha_", {rotation = 90,startIdx = 1,isOne = true,delay = 1 / 30, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                FormatItem2(sData.data.etjtb.reward, true,true)
                            end
                        end
                        self:delayBack(callback)
                        -- local delay=CCDelayTime:create(0.5)
                        -- local callFunc1=CCCallFuncN:create(callback)
                        -- local acArr1=CCArray:create()
                        -- acArr1:addObject(delay)
                        -- acArr1:addObject(callFunc1)
                        -- local seq1=CCSequence:create(acArr1)
                        -- self.bgLayer:runAction(seq1)
                    end
                    sData.data.report.r=sData.data.etjtb.reward or -1
                    sData.battleType = G_FIGHT_TYPE_ETJTB
                    sData.data.islandType = G_FIGHT_TYPE_ETJTB
                    battleScene:initData(sData,nil,closeResult)
                end
            end
            local row,col = self:getGridPosById(self.curIdx)
            local function fightFun(parmTb)
                G_setFormationByIndex(G_FIGHT_TYPE_ETJTB,parmTb.fleetinfo,parmTb.hero,parmTb.equip,G_FIGHT_TYPE_ETJTB,parmTb.plane,parmTb.sequipSkill,parmTb.at,parmTb.airship)
                local function setinfo(fn, data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data then
                        acEtjtbVoApi:updateData(sData.data.etjtb) 
                        socketHelper:etjtb_battle({x = row,y = col}, goFight)
                    end
                end
                socketHelper:etjtb_setinfo(parmTb,setinfo)
            end
            local isSaved,tank,hero,equipId,planePos,equipSkill,aiTb,airShipId=G_getFormationByIndex(G_FIGHT_TYPE_ETJTB,G_FIGHT_TYPE_ETJTB)
            tankVoApi:setTankTroopsByType(G_FIGHT_TYPE_ETJTB, tank)
            heroVoApi:setHeroTroopsByType(G_FIGHT_TYPE_ETJTB, hero)
            AITroopsFleetVoApi:setAITroopsByType(G_FIGHT_TYPE_ETJTB,aiTb)
            superEquipVoApi:setBattleEquip(G_FIGHT_TYPE_ETJTB,equipId)
            planeVoApi:setBattleEquip(G_FIGHT_TYPE_ETJTB,planePos)
            redEquipVoApi:setBattleEquipSkill(G_FIGHT_TYPE_ETJTB,equipSkill)
            warAirShipTroopsVoApi:setAirShipId(G_FIGHT_TYPE_ETJTB,airShipId)
            GF_showSetTankDialog(self.layerNum+1, G_FIGHT_TYPE_ETJTB, {fightFun=fightFun})
        end
    elseif type == 6 and gridData[4] == 0 then   --探照灯  0:未领取  1:已领取 
       --弹出探照灯的弹板
       self:clickTzdBack("lq",row,col)
    elseif type == 7 then                        --传送点
        self:showDrawDialog()
    elseif type == 4 or type == 5 then            --buff 
        local gridNode = self.gridNodeArr[row][col]
        if gridNode then
            local buff = gridNode.node:getChildByTag(4455)
            if buff then
                buff:setVisible(false)
            end
        end 
    elseif type == 2 then    --宝箱
        local gridNode = self.gridNodeArr[row][col]
        if gridNode then
            local box = gridNode.node:getChildByTag(222)
            if box then
                box:setVisible(false)
            end
        end 
    end
end

function acEtjtbDialog:getGridPosById(idx)
    local col = idx % self.col
    local row =  math.ceil(idx / self.row)
    if col == 0 then
        col = self.col
    end
    return row,col
end

--移动地图
function acEtjtbDialog:runMapLayer()
    local move
    local time = 0.6
    self.isMove = true
    local row,col = self:getGridPosById(self.curIdx)
    local offset = self.gridWidth  + self.spacing
    local direction = self:checkMove(self.curIdx)
    if direction == "down" then
        move = CCMoveBy:create(time,ccp(0,-offset))
    elseif direction == "up" then
        move = CCMoveBy:create(time,ccp(0,offset))
    elseif direction == "left" then
        move = CCMoveBy:create(time,ccp(-offset,0))
    elseif direction == "right" then
        move = CCMoveBy:create(time,ccp(offset,0))
    else
        self.isMove = false
        return 
    end
    local function call()
        self:moveBack()
        self:showRect()   --显示指引绿框
        self:tzdIsRect()  --检测可视区域外的探照灯
        self:createZY()   --添加可视区域外的探照灯方向标记
        self.isMove = false
        print("移动结束------------------------>")
    end
    self.midPoint[1] = row
    self.midPoint[2] = col
    local callFunc = CCCallFunc:create(call)
    local seq = CCSequence:createWithTwoActions(move,callFunc);
    self.mapLayer:runAction(seq);
end

function acEtjtbDialog:checkMove(idx)
    local row,col = self:getGridPosById(idx)
    if row - self.midPoint[1] == 1 and col == self.midPoint[2] then               --向下运动
        return "down"
    elseif row - self.midPoint[1] == -1 and col == self.midPoint[2] then          --向上运动
        return "up"
    elseif col - self.midPoint[2] == 1 and row == self.midPoint[1] then           --向左运动
        return "left"
    elseif col - self.midPoint[2] == -1 and row == self.midPoint[1] then          --向右运动
        return "right"
    else                        --非法运动
        print("无法移动------------------------>")
        return nil
    end
end
function acEtjtbDialog:createbgBL()
    local num = 1
    local bW,bH = G_getW(self.mapLayer),G_getH(self.mapLayer)
    local size = math.ceil(bW / 512)
    for i=1,size do
        for j=1,size do
            local x = (j-1) * 512
            local y = (i-1) * 512
            local sp  = G_addSp_noPlist(self.hlBgLayer, "public/acEtjtb/ac_etjtb_hlbg.png", ccp(x,y), {anchorCcp=ccp(0,0),childNum = 1})
            self.hlbgArr[num] = sp
            num = num + 1
        end
    end
end

function acEtjtbDialog:getIntersectionPoint(p1, d1, p2, d2) 
    local  v1 = { x= d1.x - p1.x, y= d1.y - p1.y };
    local  v2 = { x= d2.x - p2.x, y= d2.y - p2.y };
    local  v3 = v1.x * v2.y - v1.y * v2.x; 
    if v3 == 0 then
        return nil;
    end
    local  t1 = ((p2.x - p1.x) * v2.y - (p2.y - p1.y) * v2.x) / v3;
    local  x = p1.x + t1 * v1.x;
    local  y = p1.y + t1 * v1.y;
    return x,y
end

function acEtjtbDialog:timeOutCallBack()
    self.isMove = false
    base:removeTimeOutEvent(self)
end

function acEtjtbDialog:dispose()
    self.curIdx = nil
    self.isMove = nil
    self.gridNodeArr = nil  --格子数组
    self.midPoint = nil  --当前位置
    self.rolePos = nil   --主角固定位置
    self.hlbgArr = nil      --海浪背景
    self.rectArr = nil      --指引绿框数组
    self.outTzdGrid = nil   --可视区域外的探照灯格子
    self.tzdZyArr = nil     --探照灯方向标
    self.miwuGridNode = nil
    self.showFadeToNodeArr = nil  --闪烁云的数组
    G_rp("public/acXygj/acXygjImage")
    G_rp("public/acEtjtb/acEtjtbEffect3") 
    G_rp("public/acEtjtb/acEtjtbEffect1") 
    G_rp("public/acEtjtb/acEtjtbEffect2") 
    G_rp("public/acEtjtb/acEtjtb") 
    G_rj("public/acEtjtb/ac_etjtb_rect.png")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
