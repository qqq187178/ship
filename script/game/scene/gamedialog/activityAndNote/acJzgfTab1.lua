acJzgfTab1 = commonDialog:new()

function acJzgfTab1:new()
    local nc = {}
    setmetatable(nc,self)
    self.__index = self

    return nc
end

function acJzgfTab1:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.selectindex = nil 
    self.allicons = {}
    self.disnum = nil
    self:initTableView()
    return self.bgLayer
end

function acJzgfTab1:initTableView()
    self.selectindex = 1 
    self.disnum = 0
    --底部光线
    local titleBkg = G_addSp_noPlist(self.bgLayer, "public/acJzgf/ac_jzgf_tab1_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=1, layerNum = self.layerNum, touchNum=1,})
    G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0), childNum = 1})

    self.centerbg = G_addSp(titleBkg, ccp(G_VisibleSizeWidth*0.5,800), "ac_jzgf_tab1_circle.png", {anchorCcp=ccp(0.5,1)})
    self.centerbg:setOpacity(0)
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg       

    --活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 0))
	acLabel:setColor(ccc3(168, 236, 249))
	acLabel:setPosition(titleBkg:getContentSize().width/2, titleBkg:getContentSize().height -  100)
    titleBkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(ccc3(254, 254, 254))
	timeLabel:setPosition(ccp(titleBkg:getContentSize().width/2, titleBkg:getContentSize().height -  125))
    titleBkg:addChild(timeLabel)
    --info按钮
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 40, titleBkg:getPositionY() - 100), 3, "ac_jzgf_tab1_info", {paramTb={{},{},{},{}}})
     
    local itembg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,370), "ac_jzgf_tab1_itembg.png", {anchorCcp=ccp(0.5,1)})
    if G_VisibleSize.height==960 and G_VisibleSize.width==640 then
        itembg:setScaleY(0.8)
        itembg:setPositionY(280)
    end
    local titlebg = G_addSp(itembg, ccp(G_VisibleSizeWidth*0.5,itembg:getContentSize().height - 10), "ac_jzgf_tab1_titlebg.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(titlebg, ccp(titlebg:getContentSize().width*0.5,titlebg:getContentSize().height*0.5), getlocal("ac_jzgf_please_selectstone"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    local numstr = getlocal("ac_jzgf_last_count", {cfg.merlimit - vo.cnum })
    self.countLb = G_addLb(itembg, ccp(G_VisibleSizeWidth*0.5,5), numstr, G_getLS(22,18), {anchorCcp=ccp(0.5,1)})
    local function merfunc()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if self.disnum > 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),28)
        else
            local function sureToBuy(selectNum)
                local function realSwitchSubTab(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret == true and sData.data.jzgf then
                        acJzgfVoApi:updateData(sData.data.jzgf) 
                        G_addOneEff(self.centerbg, ccp(self.centerbg:getContentSize().width / 2, self.centerbg:getContentSize().height / 2), 13, "ac_jzgf_liuguang_", {startIdx = 1,isOne = false, delay = 0.1, scale = 4, childNum=5,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        local delay= CCDelayTime:create(1.3)
                        local function callback()
                            FormatItem2(sData.data.reward, true ,true)
                            self.disnum = 0
                            self:updateUI()
                        end
                        local callFunc1 = CCCallFunc:create(callback)
                        local carray=CCArray:create()
                        carray:addObject(delay)
                        carray:addObject(callFunc1)
                        local seq=CCSequence:create(carray)
                        self.centerbg:runAction(seq)
                        
                    end
                end
                socketHelper:jzgf_comp(realSwitchSubTab, self.selectindex, selectNum)
            end
            local costTb = {}
            local rd = FormatItem(cfg.mergeList[self.selectindex].getProp, nil, true)
            local comp = FormatItem(cfg.mergeList[self.selectindex].acProp, nil, true)
            local comp2 = FormatItem(cfg.mergeList[self.selectindex].needProp, nil, true)
            costTb[comp[1].key] = comp[1].num
            if comp2[1].type == "aum"  then
                costTb[comp2[1].type..comp2[1].key] = comp2[1].num
            else
                costTb[comp2[1].type] = comp2[1].num
            end

            local num1 =  math.floor(bagVoApi:getItemNumId(comp[1].id)/comp[1].num)
            local num2 = math.floor(bagVoApi:getItemNumId(comp2[1].id)/comp2[1].num)
            if comp2[1].type == "aum" then
                num2 = math.floor(armyUniformVoApi:getPropList(comp2[1].key)/comp2[1].num)
            end
            local maxNum = 0
            if num1 > num2 then
                maxNum = num2
            else
                maxNum = num1
            end
            if maxNum > cfg.merlimit - vo.cnum then
                maxNum = cfg.merlimit - vo.cnum
            end
            smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1, rd[1], costTb, sureToBuy, maxNum) 
        end
    end
    self.merBtn =  G_addBtn(itembg, self.layerNum, ccp(G_VisibleSizeWidth*0.5,-30), getlocal("heroMiniSter_lb38"), "ac_jzgf_btn_yellow.png", "ac_jzgf_btn_yellow.png", merfunc, {anchorCcp=ccp(0.5,1), childNum=2})
    if cfg.merlimit - vo.cnum <= 0 then
        self.merBtn:setEnabled(false)
        self.countLb:setColor(ccc3(249, 78, 65))
    end


    -- 添加活动道具数量显示
    --石头1
    local function addfunc()
        self.parent:tabClick(1,false)
    end
    local rd = FormatItem({p={{p6408=1,index=1}}}, true ,true)[1]
    local numstr = "x" ..bagVoApi:getItemNumId(rd.id)
    local sp1 = G_addItem(titleBkg, self.layerNum, ccp(20, titleBkg:getContentSize().height - 150), 50, rd, {isNoBg=true})
    self.lb1 = G_addLb(titleBkg, ccp(sp1:getPositionX()+sp1:getContentSize().width / 2,sp1:getPositionY()), numstr, 22)
    G_addBtn(titleBkg, self.layerNum, ccp(self.lb1:getPositionX()+ 110, self.lb1:getPositionY()), "", "ac_jzgf_getbtn.png", "ac_jzgf_getbtn.png", addfunc, {anchorCcp=ccp(0,0.5), childNum=2})
    --炮弹2
    local rd2 = FormatItem({p={{p6409=1,index=1}}}, true ,true)[1]
    local numstr2 = "x" ..bagVoApi:getItemNumId(rd2.id)
    local sp2 = G_addItem(titleBkg, self.layerNum, ccp(20,titleBkg:getContentSize().height- 200), 50, rd2, {isNoBg=true})
    self.lb2 = G_addLb(titleBkg, ccp(sp2:getPositionX()+sp2:getContentSize().width /2,sp2:getPositionY()), numstr2, 22)
    G_addBtn(titleBkg, self.layerNum, ccp(self.lb2:getPositionX() + 110, self.lb2:getPositionY()), "", "ac_jzgf_getbtn.png", "ac_jzgf_getbtn.png", addfunc, {anchorCcp=ccp(0,0.5), childNum=2})
    ----end

    -- 添加合成相关的道具
    local rd = FormatItem(cfg.getProp, nil, true)
    local itemW1 = 100
    for k,v in pairs(rd) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(90 + (k-1) * 150, G_getH(itembg)/2  -  60))
        itembg:addChild(icon)
        local function selfunc()
            self.selectindex = k
            self.disnum = 0
            for i = 1, 4 do
                if i == self.selectindex then
                    self.allicons[i]:setVisible(true)
                else
                    self.allicons[i]:setVisible(false)
                end
            end
            self:addCompIcon()
        end

        local selectbg = G_addBtn(icon, self.layerNum, ccp(80,20), "", "ac_jzgf_selectbg.png", "ac_jzgf_selectbg.png", selfunc, {anchorCcp=ccp(0.5,0.5)})
        local selecticon =  G_addSp(selectbg, ccp(selectbg:getContentSize().width/2,selectbg:getContentSize().height/2), "ac_jzgf_selecticon.png", {anchorCcp=ccp(0.5,0.5)})
        selecticon:setScale(0.5)
        selecticon:setVisible(false)
        self.allicons[k] = selecticon
        if k == self.selectindex then
            selecticon:setVisible(true)
        end
        local numLabel = GetTTFLabel(v.name, G_getLS(20, 14)/ iconScale)
        numLabel:setAnchorPoint(ccp(0.5, 1))
        numLabel:setPosition(90 + (k-1) * 150, G_getH(itembg)/2  -   80)
        numLabel:setDimensions(CCSizeMake(150, 0))
        itembg:addChild(numLabel, 1)
    end
    self:addCompIcon()
end

-- 添加合成消耗物品
function acJzgfTab1:addCompIcon()
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    self.centerbg:removeAllChildrenWithCleanup(true)
    self.disnum = 0
    -- 中间物品
    local rd = FormatItem(cfg.mergeList[self.selectindex].getProp, nil, true)
    local icon,iconScale
    icon,iconScale = G_getItemIcon(rd[1],110,true,self.layerNum,function()end)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(self.centerbg:getContentSize().width/2, self.centerbg:getContentSize().height/2))
    self.centerbg:addChild(icon)


    --消耗物品、
    local comp = FormatItem(cfg.mergeList[self.selectindex].acProp, nil, true)
    local icon1,iconScale1
    icon1,iconScale1 = G_getItemIcon(comp[1],85,true,self.layerNum,function()end)
    icon1:setTouchPriority(-(self.layerNum-1)*20-2)
    icon1:setAnchorPoint(ccp(0.5,0.5))
    icon1:setPosition(ccp(self.centerbg:getContentSize().width/4 - 35, self.centerbg:getContentSize().height *3 /4 - 30))
    self.centerbg:addChild(icon1)
    local numbg1 = G_addSp(self.centerbg, ccp(self.centerbg:getContentSize().width/4 - 35, self.centerbg:getContentSize().height *3 /4 - 90), "ac_jzgf_tab1_numbg.png", {anchorCcp=ccp(0.5,0.5)})
    local num1str = bagVoApi:getItemNumId(comp[1].id).."/"..comp[1].num
    local num1lb = G_addLb(numbg1, ccp(numbg1:getContentSize().width /2,numbg1:getContentSize().height/2), num1str, 20)
    num1lb:setAnchorPoint(ccp(0.5, 0.5))
    if bagVoApi:getItemNumId(comp[1].id) < comp[1].num then
        self.disnum =  self.disnum + 1
        num1lb:setColor(ccc3(249, 78, 65))
    end
   
    local comp2 = FormatItem(cfg.mergeList[self.selectindex].needProp, nil, true)
    local icon2,iconScale2
    icon2,iconScale2 = G_getItemIcon(comp2[1],85,true,self.layerNum,function()end)
    icon2:setTouchPriority(-(self.layerNum-1)*20-2)
    icon2:setAnchorPoint(ccp(0.5,0.5))
    icon2:setPosition(ccp(self.centerbg:getContentSize().width *3/4  +40 , self.centerbg:getContentSize().height/4 + 40))
    self.centerbg:addChild(icon2)
    local numbg2 = G_addSp(self.centerbg, ccp(self.centerbg:getContentSize().width *3/4  +40 , self.centerbg:getContentSize().height/4  -20), "ac_jzgf_tab1_numbg.png", {anchorCcp=ccp(0.5,0.5)})
    local owenum = bagVoApi:getItemNumId(comp2[1].id)
    if comp2[1].type == "aum" then
        owenum = armyUniformVoApi:getPropList(comp2[1].key)
    end
    local num2str = owenum.."/"..comp2[1].num
    local num2lb = G_addLb(numbg2, ccp(numbg1:getContentSize().width /2,numbg1:getContentSize().height/2), num2str, 20)
    num2lb:setAnchorPoint(ccp(0.5, 0.5))
    if owenum < comp2[1].num then
        self.disnum =  self.disnum + 1
        num2lb:setColor(ccc3(249, 78, 65))
    end

end

function acJzgfTab1:updateUI()
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.lb1 and tolua.cast(self.lb1,"CCLabelTTF") then
        local rd = FormatItem({p={{p6408=1,index=1}}}, true ,true)[1]
        local numstr = "x" ..bagVoApi:getItemNumId(rd.id)
        self.lb1:setString(numstr)
    end
    if self.lb2 and tolua.cast(self.lb2,"CCLabelTTF") then
        local rd2 = FormatItem({p={{p6409=1,index=1}}}, true ,true)[1]
        local numstr2 = "x" ..bagVoApi:getItemNumId(rd2.id)
        self.lb2:setString(numstr2)
    end 
    if self.countLb and tolua.cast(self.countLb,"CCLabelTTF") then
        local numstr = getlocal("ac_jzgf_last_count", {cfg.merlimit - vo.cnum })
        self.countLb:setString(numstr)
        if cfg.merlimit - vo.cnum <= 0 then
            self.merBtn:setEnabled(false)
            self.countLb:setColor(ccc3(249, 78, 65))
        end
    end
    self:addCompIcon()
end

function acJzgfTab1:dispose()
    self.countLb = nil 
    self.merBtn = nil
    self.selectindex = nil 
    self.disnum = nil
    for k,v in pairs(self.allicons) do
        self.allicons[k] = nil
    end
    self.allicons = nil
    self.centerbg = nil 
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end





