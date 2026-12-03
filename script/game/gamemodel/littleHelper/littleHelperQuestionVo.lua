littleHelperQuestionVo={}
function littleHelperQuestionVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function littleHelperQuestionVo:initWithData(id,title,lvLimit,endTs,reward,content,isFinished)
	self.id=id
	if title then
		self.name=title
	end
	if endTs then
		self.endTs=tonumber(endTs)
	end
	if lvLimit then
		self.lv=tonumber(lvLimit)
	end
	if reward then
	    self.reward=reward
	end
	if content then
	    self.content={}
	    local answerType--题目类型 1 单选 2 简答 3多选
	    local answerTb--答案集合
	    for k,v in pairs(content) do--v[2][5]代表类型 1 单选 2 简答 3多选
	    	answerType = 1
	    	answerTb = {}
	    	for i=1,SizeOfTable(v[2]) do
	    		if i < 5 then
	    			answerTb[i] = v[2][i]
	    		elseif i == 5 then
	    			answerType = tonumber(v[2][i])
	    		end
	    	end
	    	table.insert(self.content,{title=v[1],answer=answerTb,id = k,type=answerType})
	    end
        local function sortFunc(a,b)
            if a and b and a.id and b.id then
                return tonumber(RemoveFirstChar(a.id))<tonumber(RemoveFirstChar(b.id))
            end
        end
	    table.sort(self.content, sortFunc )
	end
	if isFinished then
		self.finished = isFinished--是否已经完成问卷 0 未完成  1 完成
	end
end

function littleHelperQuestionVo:setFinished()
	self.finished = 1
end

function littleHelperQuestionVo:getFinished()
	return self.finished
end

function littleHelperQuestionVo:setIsNew(isNew)
	self.isNew = isNew
end

function littleHelperQuestionVo:getIsNew()
	return self.isNew
end