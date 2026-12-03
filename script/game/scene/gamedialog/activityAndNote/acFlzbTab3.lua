acFlzbTab3=commonDialog:new()

function acFlzbTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFlzbTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acFlzbTab3:initTableView()
    local vo=acFlzbVoApi:getAcVo()
    self.tvLen=math.ceil(#vo.acCfg.rechargeShopList/3)
    self.tvW=G_SW
    self.tvH=180
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum+2, CCSizeMake(self.tvW, G_SH-380-50), callFun, callFun2, self.tvH, self.tvLen)
end

function acFlzbTab3:tvHandler(cell,idx,cellH)
    local tw=G_SW
    local posTb={tw*0.125,tw*0.375,tw*0.625,tw*0.875}
    local vo=acFlzbVoApi:getAcVo()
    for i=1,4 do
      local ixs=idx*4+i-1
      if ixs>#vo.acCfg.rechargeShopList then
          return cell
      end
      if vo.acCfg.rechargeShopList[ixs + 1] == nil then
          break
      end
      local cellSp = LuaCCSprite:createWithSpriteFrameName("supplyShop_itemBg.png",function()end)
      cellSp:setAnchorPoint(ccp(0.5,0))
      -- cellSp:setOpacity(0)
      cellSp:setPosition(posTb[i],0)
      cell:addChild(cellSp)
      self:initCell(cellSp,ixs)
    end
end

function acFlzbTab3:initCell(cell,idx)
    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg.rechargeShopList[idx+1]
    local item=FormatItem(cfg.r, true, true)[1]
    local canBuyNum=cfg.limit-vo.rs[idx+1]
    local ix=1
    local curPrice=cfg.needProp.p[1].p5995
    local itemNum=bagVoApi:getItemNumId(5995)
    local costBuyNum=math.floor(itemNum/curPrice)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function sureFun(buyNum)
                -- print(buyNum)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.flzb then
                        acFlzbVoApi:updateData(sData.data.flzb) 
                        FormatItem2(sData.data.flzb.reward, true, true)
                        bagVoApi:useItemNumId(5995,buyNum*curPrice)
                        self:updateUI()
                        G_dadian2("flzb_tab3_"..(idx+1), buyNum)

                        if self.parent and self.parent.updatePro then
                            self.parent:updatePro()
                        end
                    end
                end
                socketHelper:flzb_rshop(idx+1, buyNum, realSwitchSubTab)
            end

            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum + 1
            params.titleStr = " "
            params.width = 540
            params.height = 500
            params.jpgBg = true

            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = sureFun
            params.dataTb.item = item
            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
            params.dataTb.selectMax = math.min(canBuyNum,costBuyNum)
            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
            params.dataTb.costItem = { pic = "propIcon_p5995.png", num = curPrice, scale = 0.35}
            G_showSelectNumNewSD(params)

            -- local td = acFlzbExDialog:new()
            -- local itemNum=bagVoApi:getItemNumId(5995)
            -- local costBuyNum=math.floor(itemNum/curPrice)
            -- local canBuyNum=cfg.limit-vo.rs[idx+1]
            -- local maxNum=math.min(canBuyNum,costBuyNum)
            -- td:init(self.layerNum+1,sureFun,1,maxNum,curPrice)
        end
    end

    local bkgW=G_getW(cell)
    local bkgH=G_getH(cell)
    local icon, iconScale = G_getItemIcon(item, 80, true, self.layerNum+2)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setPosition(bkgW*0.5,bkgH-35)
    cell:addChild(icon)

    local picNumsStr = GetTTFLabel("x"..item.num,18)
    picNumsStr:setAnchorPoint(ccp(1,0))
    picNumsStr:setPosition(ccp(icon:getPositionX()+40,icon:getPositionY()-80))
    cell:addChild(picNumsStr,2)


    local btnItem1=GetButtonItem("supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png","supplyShop_btn_itemBuy.png",touch,idx+1)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    -- btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(bkgW*0.5,0))
    cell:addChild(btn1)
    if curPrice > itemNum or canBuyNum < 1 then
        btn1:setEnabled(false)
        btnItem1:setEnabled(false)
    end

    local sy=160
    local lastNumLb = GetTTFLabel(getlocal("ac_qgjz_lb15",{canBuyNum,cfg.limit}),18)
    lastNumLb:setAnchorPoint(ccp(0.5,0.5))
    lastNumLb:setPosition(bkgW*0.5,sy-110)
    cell:addChild(lastNumLb)

    local rd={}
    rd.p={}
    rd.p[1]={}
    rd.p[1]["p5995"]=1
    local item1=FormatItem(rd, true, true)[1]
    local goldIcon=G_addItem(cell, self.layerNum+2, ccp(icon:getPositionX()-50,sy-145), 36, item1, {anchorCcp=ccp(0,0.5), touchNum=5, isHideInfoPanelNum=true,isNoBg=true,isShowTip=false})

    -- local goldIcon = CCSprite:createWithSpriteFrameName("acFlzb_itemIcon.png")
    -- goldIcon:setScale(0.4)
    -- goldIcon:setAnchorPoint(ccp(0,0.5))
    -- goldIcon:setPosition(icon:getPositionX()-50,sy-75)
    -- cell:addChild(goldIcon,1)

    local costStr2 = GetTTFLabel(curPrice,18)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(goldIcon:getPositionX()+50,goldIcon:getPositionY())
    cell:addChild(costStr2,1)

    if canBuyNum < 1 then
        goldIcon:setVisible(false)
        costStr2:setVisible(false)
        G_addLb(cell,ccp(bkgW*0.5,goldIcon:getPositionY()),getlocal("soldOut"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    -- costStr2:setColor(G_ColorGreen)
end

function acFlzbTab3:updateUI()
    local vo = acFlzbVoApi:getAcVo()
    if vo and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- recordPoint.y=0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acFlzbTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
